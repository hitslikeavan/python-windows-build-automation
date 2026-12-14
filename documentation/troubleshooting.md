[← Project overview](../README.md) · [Implementation](implementation.md) · [Security and rollback](security-considerations.md)

# Troubleshooting guide

The software inventory mixed launchers, per-user installs, machine-wide interpreters and Python copies embedded in other applications. Even a working installer would cover only a subset of that inventory.

| Symptom | How I would isolate it | Validation |
|---|---|---|
| Hash mismatch | Stop before extraction and independently confirm the archive and expected value. | The reviewed source digest agrees exactly. |
| Build passed but detection fails | Check the actual path, PE machine field and ProductVersion. The detector is intentionally narrow. | Test a clean install and a negative control in the same host bitness. |
| Launcher has a newer number | Inventory the interpreter selected by the application and the scope of the installation. | Confirm the application's runtime path and version. |
| A bundled Python remains flagged | A system installer cannot be assumed to replace a vendor-owned runtime. | Validate the host application's supported update. |

## Reproduce the decision

![Annotated synthetic output](../screenshots/lab-results.png)

Only Lab-A qualifies for this pilot. A newer minor version, an x86 binary or a bundled interpreter needs a different decision.

[Inspect the captured rows](../examples/observed.json) · [Open the test cases](../tests/Project.Tests.ps1)

## Historical boundary

The [original Windows build](https://github.com/hitslikeavan/cpython-31318-windows-build/actions/runs/44767116361) completed successfully on **November 20, 2026**. It checked the built interpreter and uploaded the installer. Clean-machine installation and a successful enterprise rollout remain unverified.
