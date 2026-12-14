[← Project overview](../README.md) · [Implementation](implementation.md) · [Troubleshooting](troubleshooting.md)

# Security and rollback

**Build trust.** The original job used a hosted runner and a read-only repository token. This workflow needs no tenant credentials. Review workflow revisions and transitive dependencies before a manual run. Hosted execution can consume build minutes.

**Release boundary.** A matching digest confirms equality to a reference. A publisher signature provides a different assurance. The workflow does not sign the executable. Do not bypass signing or application-control requirements.

**Recovery.** Retain a tested prior package, the application's environment definition and a disposable VM snapshot. Stop on unexpected PATH changes, broken imports or a workload failure. Restore the pilot snapshot and retest the original workload. Do not downgrade unrelated Python installations.

## Scope of verification

The bundled test suite uses synthetic inputs and temporary local files. It does not check a live tenant, deploy software or change enterprise settings. The decision table and screenshot were produced for this portfolio. No production export is included.
