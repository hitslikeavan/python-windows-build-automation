Describe 'CPython candidate selection' {
    It 'holds other minors and per-user installs' {
        $r=& "$PSScriptRoot/../scripts/Get-PythonPlan.ps1"
        if ($r[3].Decision -ne 'User context' -or $r[5].Decision -ne 'Compatibility hold') { throw 'Scope leak' }
    }
    It 'does not treat a launcher or embedded copy as a machine runtime' {
        $r=& "$PSScriptRoot/../scripts/Get-PythonPlan.ps1"
        if ($r[2].Decision -ne 'Verify runtime' -or $r[4].Decision -ne 'Vendor review') { throw 'Misclassified' }
    }
    It 'selects exactly one compatible candidate' {
        $r=@(& "$PSScriptRoot/../scripts/Get-PythonPlan.ps1" | Where-Object Decision -eq 'Pilot candidate')
        if ($r.Count -ne 1 -or $r[0].Asset -ne 'Lab-A') { throw 'Selection changed' }
    }
    It 'accepts the matching digest and rejects a wrong digest' {
        $p="$PSScriptRoot/../examples/runtimes.csv"
        $v=& "$PSScriptRoot/../scripts/Test-InstallerDigest.ps1" -Installer $p -Expected (Get-FileHash $p).Hash
        $failed=$false
        try { & "$PSScriptRoot/../scripts/Test-InstallerDigest.ps1" $p ('0'*64) }
        catch { $failed=$_.Exception.Message -match 'mismatch' }
        if (!$failed -or !$v.DigestMatches) { throw 'Digest check failed' }
    }
}
