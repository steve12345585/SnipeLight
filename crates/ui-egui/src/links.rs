//! Community and project links (Help menu, About dialog, top-bar Discord button).

/// The app's id in Snipe URLs.
pub const APP: &str = "snipelight";
/// The Snipe community Discord.
pub const DISCORD: &str = "https://discord.gg/vs3eh5YhX";
/// The Snipe website.
pub const WEBSITE: &str = "https://github.com/steve12345585/snipelight";
/// This app's page on the Snipe website.
pub const APP_PAGE: &str = "https://github.com/steve12345585/snipelight";
/// This app's source repository.
pub const GITHUB: &str = "https://github.com/steve12345585/snipelight";

/// (UI command id, menu label, URL) for each link, in Help-menu order.
/// The user documentation (docs/ in the repository).
pub const HELP: &str = "https://github.com/steve12345585/snipelight/tree/main/docs";
/// SnipeLight's board on the Snipe support forums.
pub const FORUM: &str = "https://snipesearch.proboards.com/board/17/sniplight";

pub const LINKS: &[(&str, &str, &str)] = &[
    ("app.help", "SnipeLight Help", HELP),
    ("app.support", "Support Forums…", FORUM),
    ("app.discord", "Join the Snipe Discord…", DISCORD),
    ("app.website", "SnipeLight Website", APP_PAGE),
    ("app.github", "SnipeLight on GitHub", GITHUB),
    ("app.snipe", "Snipe Website", WEBSITE),
    ("app.feedback", "Send Feedback…", FEEDBACK),
];

/// Where feedback and bug reports go.
pub const FEEDBACK: &str = "https://github.com/steve12345585/snipelight/issues/new";

/// The URL behind a link command id.
pub fn url_of(cmd: &str) -> Option<&'static str> {
    LINKS.iter().find(|(id, _, _)| *id == cmd).map(|(_, _, u)| *u)
}

/// Open `url` in the user's browser (through the host's `open_url` service).
pub fn open(app: &mut crate::SnipeLightApp, url: &str) -> Result<serde_json::Value, String> {
    let open = app.services.open_url.as_mut().ok_or("can't open links here")?;
    open(url)?;
    Ok(serde_json::json!({ "url": url }))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn links_are_https_and_name_this_app() {
        for (id, label, url) in LINKS {
            assert!(url.starts_with("https://"), "{id}");
            assert!(!label.is_empty());
            assert_eq!(url_of(id), Some(*url));
        }
        assert!(APP_PAGE.ends_with(&format!("/{APP}")));
        assert!(GITHUB.ends_with(&format!("/steve12345585/{APP}")));
    }
}
