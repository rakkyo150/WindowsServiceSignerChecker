param(
    [string]$OutputCsv
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-ExecutablePathFromCommandLine {
    param(
        [AllowNull()]
        [AllowEmptyString()]
        [string]$CommandLine
    )

    if ($null -eq $CommandLine) {
        return $null
    }

    $trimmed = $CommandLine.Trim()
    if ([string]::IsNullOrWhiteSpace($trimmed)) {
        return $null
    }

    $exePath = $null

    if ($trimmed.StartsWith('"')) {
        $match = [regex]::Match($trimmed, '^"(?<exe>[^\"]+)"')
        if ($match.Success) {
            $exePath = $match.Groups['exe'].Value
        }
    }
    else {
        $match = [regex]::Match($trimmed, '^(?<exe>.+?\.exe)\b', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($match.Success) {
            $exePath = $match.Groups['exe'].Value
        }
        else {
            $exePath = ($trimmed -split '\s+', 2)[0]
        }
    }

    if ([string]::IsNullOrWhiteSpace($exePath)) {
        return $null
    }

    return [Environment]::ExpandEnvironmentVariables($exePath.Trim())
}

function Get-SignerName {
    param(
        [Parameter(Mandatory = $true)]
        [string]$FilePath
    )

    if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) {
        return '(Executable Not Found)'
    }

    try {
        $sig = Get-AuthenticodeSignature -FilePath $FilePath
    }
    catch {
        return "(Signature Check Error: $($_.Exception.Message))"
    }

    if ($null -eq $sig.SignerCertificate) {
        return '(Unsigned or Unknown Signer)'
    }

    $simpleName = $sig.SignerCertificate.GetNameInfo(
        [System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName,
        $false
    )

    if (-not [string]::IsNullOrWhiteSpace($simpleName)) {
        return $simpleName
    }

    return $sig.SignerCertificate.Subject
}

$services = Get-CimInstance -ClassName Win32_Service

$results = foreach ($service in $services) {
    $exePath = Get-ExecutablePathFromCommandLine -CommandLine ([string]$service.PathName)

    $signer = if ($null -eq $exePath) {
        '(Executable Path Not Parsed)'
    }
    else {
        Get-SignerName -FilePath $exePath
    }

    [PSCustomObject]@{
        Signer         = $signer
        ServiceName    = $service.Name
        DisplayName    = $service.DisplayName
        State          = $service.State
        StartMode      = $service.StartMode
        ExecutablePath = $exePath
        RawCommandLine = $service.PathName
    }
}

$sorted = $results |
    Sort-Object -Property Signer, ServiceName

$groups = $sorted |
    Group-Object -Property Signer |
    Sort-Object -Property @{ Expression = 'Count'; Descending = $true }, Name

foreach ($group in $groups) {
    Write-Host "`n=== Signer: $($group.Name) ($($group.Count) services) ==="
    $group.Group |
        Sort-Object -Property ServiceName |
        Format-Table -Property ServiceName, DisplayName, State, StartMode, ExecutablePath -AutoSize
}

if ($OutputCsv) {
    $sorted | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
    Write-Host "`nCSV output written to: $OutputCsv"
}
