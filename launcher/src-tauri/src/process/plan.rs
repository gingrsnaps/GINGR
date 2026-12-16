use super::*;

// Older runtimes accept these Full and Fast spellings too. Balanced needs
// a newer runtime and must never silently run a different preparation mode.
pub(super) fn prepare_args(mode: &str) -> &'static [&'static str] {
    match mode {
        "fast" => &[],
        "balanced" => &["--prepare-mode", "balanced"],
        _ => &["--pipelines"],
    }
}

pub(super) fn append_action_args(
    child: &mut Command,
    config: &Config,
    kind: Kind,
    translate: bool,
) {
    match kind {
        Kind::Play => {} // Already built by prepare_command.
        Kind::Shaders => {
            crate::platform::prepare(child, config, translate);
            child.args(prepare_args(&config.launch.prepare_mode));

        }
        Kind::Profile => {
            child.arg("nvprofile");
        }
    }
}

pub(super) fn unsupported_preparation(lower: &str) -> bool {
    (lower.contains("--prepare-mode") && lower.contains("unexpected argument"))
        || (lower.contains("prepare-shaders")
            && (lower.contains("unrecognized subcommand")
                || lower.contains("unknown command")
                || lower.contains("unexpected argument")
                || lower.contains("unknown subcommand")))
}

// A portable config may have been created on an RTX machine. Only
// change this launch, preserving the saved choices for that PC.
pub(super) fn configure_for_vendor(
    config: &mut Config,
    kind: Kind,
    vendor_id: Option<u32>,
) -> Result<bool> {
    let nvidia = vendor_id == Some(0x10de);
    ensure!(
        kind != Kind::Profile || nvidia,
        "NVIDIA profile requires an NVIDIA GPU."
    );
    if !nvidia {
        config.launch.use_mfg_unlocker = false;
        config.launch.dlss_int8 = "off".into();
        config.launch.dlss_preset = DEFAULT.into();
    }
    Ok(nvidia)
}

pub(super) fn planned(
    ctx: &LaunchContext,
    config: &Config,
    root: &Path,
    kind: Kind,
    translate: bool,
) -> Result<Command> {
    let warp = ctx.warp();
    let create = |write| -> Result<Command> {
        let mut child = build(ctx, config, root, kind, warp.as_deref(), write)?;
        append_action_args(&mut child, config, kind, translate);
        #[cfg(windows)]
        if kind == Kind::Shaders && !translate {
            let hardware = crate::hardware::detect();
            let jobs = preparation_jobs(hardware.logical_cores, hardware.ram_bytes, hardware.vendor_id);
            child.arg("--jobs").arg(jobs.to_string());
        }
        Ok(child)
    };
    if crate::platform::WRAPPED {
        let dry = create(false)?;
        ctx.preflight(&dry, false)?;
        if kind == Kind::Shaders {
            return Ok(dry);
        }
    }
    create(true)
}

#[cfg(windows)]
fn preparation_jobs(logical: usize, ram: Option<u64>, vendor: Option<u32>) -> usize {
    let cap = match ram.map(|bytes| bytes / (1 << 30)) {
        Some(0..=15) => 4, Some(16..=23) => 6, Some(24..=47) => 8, Some(48..) => 12, None => 4,
    };
    (logical / 2).max(1).min(cap).min(if vendor == Some(0x1002) { 8 } else { 24 })
}
#[cfg(all(test, windows))]
#[test]
fn conservative_preparation_worker_budget() {
    assert_eq!(preparation_jobs(20, Some(32 << 30), Some(0x10de)), 8);
    assert_eq!(preparation_jobs(8, None, None), 4);
    assert_eq!(preparation_jobs(1, None, None), 1);
}
