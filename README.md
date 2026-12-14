# Building a Windows installer for a pinned Python runtime

![GitHub Actions · CPython · PowerShell · Intune](diagrams/technologies.svg)

**Verified build** · Build engineering · [Implementation](documentation/implementation.md) · [Troubleshooting](documentation/troubleshooting.md) · [Security](documentation/security-considerations.md)

## Project overview

I built a Windows x64 installer from the CPython 3.13.18 source release when a workload needed to stay on the 3.13 line. A normal upgrade to a newer minor version would have changed the compatibility question.

### Business problem

The software inventory mixed launchers, per-user installs, machine-wide interpreters and Python copies embedded in other applications. Even a working installer would cover only a subset of that inventory.

### What I did

I used a manually dispatched GitHub Actions workflow on a Windows runner, verified the source archive, built the installer, checked the interpreter and packaged a digest with the artifact. I also worked on detecting the machine-wide runtime for an Intune pilot.

## Results and business impact

The [original Windows build](https://github.com/hitslikeavan/cpython-31318-windows-build/actions/runs/44767116361) completed successfully on **November 20, 2026**. It checked the built interpreter and uploaded the installer. Clean-machine installation and a successful enterprise rollout remain unverified.

> **Evidence note** — The demonstration uses synthetic inputs. Its results are separate from my historical observations above.

## Architecture and workflow

```mermaid
flowchart TD
  A["Manual dispatch"] --> B{"Source hash matches?"}
  B -->|No| C["Stop"]
  B -->|Yes| D["Build x64 installer"]
  D --> E["Check version, pointer size, SSL and SQLite"]
  E --> F["Upload EXE and digest"]
  F -.-> G["Proposed clean VM test"]
  G -.-> H["Proposed Intune pilot"]
```

Dashed arrows show proposed deployment checks beyond the recorded build.

## Implementation

Verify the archive, compile on Windows and test the interpreter. Review package integrity and compatibility before any pilot.

[Read the step-by-step guide](documentation/implementation.md) · [Workflow SVG](diagrams/workflow.svg) · [Decision diagram](diagrams/decision.svg)

### Run the demonstration

From the repository root, use Windows PowerShell 5.1 or PowerShell 7 on Windows. This command reads local examples and requires no tenant credentials.

```powershell
./scripts/Get-PythonPlan.ps1 | Format-Table -AutoSize
```

![Synthetic PowerShell results for Build engineering](screenshots/lab-results.png)

**How to read the result.** Only Lab-A qualifies for this pilot. A newer minor version, an x86 binary or a bundled interpreter needs a different decision.

[Captured JSON](examples/observed.json) · [Standalone HTML report](examples/report.html) · [Test cases](tests/Project.Tests.ps1)

## Scripts and source code

| File | Purpose |
|---|---|
| [build-python.yml](.github/workflows/build-python.yml) | Manually builds and checks the historical Windows installer on a hosted runner. |
| [Get-PythonPlan.ps1](scripts/Get-PythonPlan.ps1) | Classifies runtime records by ownership, architecture, version and scope. |
| [Test-InstallerDigest.ps1](scripts/Test-InstallerDigest.ps1) | Compares a staged artifact to an independent SHA-256 without launching it. |
| [Detect-Python313.ps1](scripts/detection/Detect-Python313.ps1) | Standalone Win32 detection candidate for the native machine-wide path. |

<details>
<summary>Verify the example and inspect the workflow</summary>

Run `./tests/Verify.ps1` from the project root with Pester installed. It parses the PowerShell files, compares the demonstration with the captured output and runs the [project tests](tests/Project.Tests.ps1). The [Windows workflow](.github/workflows/checks.yml) supports manual runs and relevant pull requests. It checks both PowerShell hosts and runs PSScriptAnalyzer when available.

Treat any optional connected step in the implementation guide as a separate lab exercise.

</details>

## Challenges and troubleshooting

**Hash mismatch.** Stop before extraction and independently confirm the archive and expected value. The reviewed source digest agrees exactly.

[Review the other failure cases and validation steps](documentation/troubleshooting.md)

## Security considerations

**Build trust.** The original job used a hosted runner and a read-only repository token. This workflow needs no tenant credentials. Review workflow revisions and transitive dependencies before a manual run. Hosted execution can consume build minutes.

[Deployment boundaries and rollback](documentation/security-considerations.md)

## What I learned

Launcher-only entries and bundled runtimes taught me how easily a product version can be mistaken for the interpreter a workload uses. I start by identifying the executable and the application that depends on it.

### Skills demonstrated

Windows builds, version constraints, software integrity, GitHub Actions, architecture detection and deployment planning.

### Future improvements

I would run install, repair and uninstall tests on a disposable Windows image, compare the resulting file metadata with the detection rule, and add an approved signing step before distribution.

---

[Change log](CHANGELOG.md) · [Portfolio](https://github.com/hitslikeavan/hitslikeavan)
