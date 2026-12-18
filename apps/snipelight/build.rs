//! Windows only: embed the app icon and version info (VERSIONINFO) into `snipelight.exe`, so
//! Explorer, the taskbar, the Start menu and Alt-Tab show the lynx.
//!
//! On every other target this does nothing. A missing resource compiler is a warning, so a
//! cross-compile from macOS or Linux still links, unless `SNIPELIGHT_REQUIRE_WINRES=1` turns it
//! into an error (for release and Nightly builds).

#[path = "src/build_channel.rs"]
mod build_channel;

fn main() {
    println!("cargo:rerun-if-changed=build.rs");
    println!("cargo:rerun-if-env-changed=SNIPELIGHT_BUILD_CHANNEL");
    println!("cargo:rustc-check-cfg=cfg(snipelight_nightly_v1)");
    // Only the Nightly producer sets this; anything else is a build error, never a silent fallback.
    let nightly = match std::env::var("SNIPELIGHT_BUILD_CHANNEL").as_deref() {
        Ok("nightly-v1") => {
            println!("cargo:rustc-cfg=snipelight_nightly_v1");
            true
        }
        // An empty value (an unset CI input) means the default stable build.
        Ok("stable" | "") | Err(std::env::VarError::NotPresent) => false,
        _ => {
            eprintln!("unsupported SNIPELIGHT_BUILD_CHANNEL (expected stable or nightly-v1)");
            std::process::exit(1);
        }
    };
    println!("cargo:rerun-if-changed=../../assets/app-icon/snipelight.ico");
    println!("cargo:rerun-if-changed=../../assets/app-icon/snipelight-nightly.ico");
    println!("cargo:rerun-if-env-changed=SNIPELIGHT_REQUIRE_WINRES");
    println!("cargo:rerun-if-env-changed=SNIPELIGHT_VERSION");
    println!("cargo:rerun-if-env-changed=SNIPELIGHT_OVERRIDE_VERSION");
    let built_version = if nightly {
        // The feed identity: SNIPELIGHT_VERSION, or the packaging scripts' SNIPELIGHT_OVERRIDE_VERSION.
        match std::env::var("SNIPELIGHT_VERSION").or_else(|_| std::env::var("SNIPELIGHT_OVERRIDE_VERSION")) {
            Ok(version) if build_channel::is_nightly_version(&version) => version,
            _ => {
                eprintln!("nightly-v1 requires an explicit SNIPELIGHT_VERSION feed identity");
                std::process::exit(1);
            }
        }
    } else {
        std::env::var("CARGO_PKG_VERSION").unwrap_or_default()
    };
    println!("cargo:rustc-env=SNIPELIGHT_BUILT_VERSION={built_version}");
    println!("cargo:rerun-if-env-changed=SNIPELIGHT_BUILD_SHA");
    let built_commit = std::env::var("SNIPELIGHT_BUILD_SHA").unwrap_or_default();
    if nightly && !(built_commit.len() == 40 && built_commit.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))) {
        eprintln!("nightly-v1 requires the exact SNIPELIGHT_BUILD_SHA source commit");
        std::process::exit(1);
    }
    println!("cargo:rustc-env=SNIPELIGHT_BUILD_COMMIT={built_commit}");

    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }
    let mut res = winresource::WindowsResource::new();
    res.set_icon(build_channel::windows_icon_path(nightly))
        .set("ProductName", if nightly { "SnipeLight Nightly" } else { "SnipeLight" })
        .set(
            "FileDescription",
            if nightly { "SnipeLight Nightly photo library and raw developer" } else { "SnipeLight photo library and raw developer" },
        )
        .set("LegalCopyright", "Copyright (c) the SnipeLight authors. MIT OR Apache-2.0.")
        .set("OriginalFilename", "snipelight.exe")
        .set("InternalName", "snipelight");
    if nightly {
        // The Launcher verifies the PE ProductVersion against the exact feed identity, not FileVersion.
        res.set("ProductVersion", &built_version);
    }
    if let Err(e) = res.compile() {
        if std::env::var_os("SNIPELIGHT_REQUIRE_WINRES").is_some() {
            panic!("embedding Windows resources failed: {e}");
        }
        println!("cargo:warning=snipelight.exe built without icon/version resources: {e}");
    }
}
