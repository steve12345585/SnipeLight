//! Give memory the system allocator keeps after frees back to the system
//! ([`snipelight_engine::memory::set_release_hook`]). The platform call lives in
//! `snipelight-sysmem`, the workspace's only crate allowed `unsafe`.

/// Install the hook.
pub fn install() {
    snipelight_engine::memory::set_release_hook(release);
}

fn release() {
    let _ = snipelight_sysmem::release_free_memory();
}
