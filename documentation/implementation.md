[← Project overview](../README.md) · [Troubleshooting](troubleshooting.md) · [Security and rollback](security-considerations.md)

# Building a Windows installer for a pinned Python runtime

**Implementation guide** · Verified build

I used a manually dispatched GitHub Actions workflow on a Windows runner, verified the source archive, built the installer, checked the interpreter and packaged a digest with the artifact. I also worked on detecting the machine-wide runtime for an Intune pilot.

![Source archive · Recorded SHA-256 · Digest matches? · Stop the build · Build and verify](../diagrams/decision.svg)

**On this page**  
Trace the successful build · Proposed deployment validation · Technical references

## Trace the successful build

The [original workflow at its recorded commit](https://github.com/hitslikeavan/cpython-31318-windows-build/blob/6d238f21370a1c6c519995952ced85936ce9246b/.github/workflows/build-python.yml) is the historical source. The [portfolio workflow](../.github/workflows/build-python.yml) preserves its manual trigger, source checksum, build and interpreter checks. The upload action is pinned to a specific revision here.

1. The job requests read-only repository contents permissions and selects a Windows Server 2022 runner. Dispatch is manual so a documentation edit cannot start a long build.
2. Download the source archive and compare it with the expected SHA-256 before extraction. Review the expected value through an independent trusted channel before a new run. The digest covers the archive, not every subsequent build dependency.
3. Use the release build tool from the extracted source tree. Skipping profile-guided optimization, NuGet and ZIP packaging limits the outputs and changes the build characteristics relative to an upstream release.

```bat
call Tools\msi\buildrelease.bat -x64 --skip-pgo --skip-nuget --skip-zip
```

4. Run the newly built interpreter in isolated mode, verify the version tuple and 64-bit pointer size and import SSL and SQLite. The workflow places the installer and a generated checksum in `dist` for a short-lived upload. A successful upload does not imply continued artifact availability.
5. Before opening a package, compare it with a digest from a separately trusted build record.

```powershell
$exe = Read-Host 'Path to the staged installer'
$sha = Read-Host 'Approved SHA-256'
./scripts/Test-InstallerDigest.ps1 -Installer $exe -Expected $sha
```

## Proposed deployment validation

Use the manual build only as a historical exercise. Review the current approved patch level and runner availability first. No installer is distributed here.

1. Inventory the exact application dependency and python.exe it invokes. Compare machine scope, user scope, architecture and ownership with `Get-PythonPlan.ps1`. A launcher is insufficient evidence.
2. Snapshot a disposable Windows VM. Record the installed runtimes and application smoke test before using a trusted, approved build. Respect application-control policy and stop on an untrusted signer.
3. For an approved package, evaluate the following *lab* command from the package directory after confirming the installer's supported options. Keep PATH changes out of this pilot.

```powershell
$arguments = '/quiet InstallAllUsers=1 PrependPath=0 Include_test=0'
$result = Start-Process -FilePath $exe -ArgumentList $arguments -PassThru -Wait
$result.ExitCode
```

4. Compare the actual install path and ProductVersion with the [Intune detector](../scripts/detection/Detect-Python313.ps1). Configure a System-context Win32 app and use the detector in a native 64-bit host. It requires a matching PE architecture and the historical 3.13 patch floor. If the custom build's metadata differs, hold the pilot and revise the rule against observed output.
5. Launch the dependent application, validate its environment, test uninstall and restore the VM. Verify both a matching and a nonmatching device before proposing wider deployment.

## Technical references

[Win32 deployment and detection](https://learn.microsoft.com/en-us/intune/intune-service/apps/apps-win32-add)
