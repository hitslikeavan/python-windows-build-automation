#requires -Version 5.1
# Standalone Win32 app detection. Machine-wide CPython in the standard x64
# location only. Read version metadata and the PE header without running Python.
$ErrorActionPreference='Stop'
try {
    if (![Environment]::Is64BitProcess) { exit 1 }
    $root=Join-Path $env:ProgramFiles 'Python313'
    $file=Get-Item -LiteralPath (Join-Path $root 'python.exe')
    foreach ($part in @((Get-Item -LiteralPath $root),$file)) {
        if ($part.Attributes -band [IO.FileAttributes]::ReparsePoint) { exit 1 }
    }
    $stream=[IO.File]::OpenRead($file.FullName)
    try {
        $reader=[IO.BinaryReader]::new($stream)
        if ($reader.ReadUInt16() -ne 0x5A4D) { exit 1 }
        $stream.Position=60
        $stream.Position=$reader.ReadUInt32()
        if ($reader.ReadUInt32() -ne 0x4550 -or $reader.ReadUInt16() -ne 0x8664) { exit 1 }
    } finally { $stream.Dispose() }
    # Validate this field on the target installer before packaging it.
    if ($file.VersionInfo.ProductVersion -notmatch '^3\.13\.(\d+)(?:\.0)?$') { exit 1 }
    if ([int]$Matches[1] -lt 18) { exit 1 }
    Write-Output 'CPython 3.13 x64 meets the historical patch floor.'
    exit 0
} catch { exit 1 }
