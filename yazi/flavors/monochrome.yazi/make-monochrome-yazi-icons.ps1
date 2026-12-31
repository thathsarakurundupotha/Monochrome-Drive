# Generate a monochrome Yazi icon section while preserving the original Nerd Font glyphs.
# Run this from the folder containing your current flavor.toml.

$ErrorActionPreference = "Stop"

$sourceFlavor = Join-Path (Get-Location) "flavor.toml"
$outputFlavor = Join-Path (Get-Location) "flavor-monochrome.toml"
$yaziVersion = "v26.9.1"
$themeUrl = "https://raw.githubusercontent.com/sxyazi/yazi/$yaziVersion/yazi-config/preset/theme-dark.toml"
$tempTheme = Join-Path $env:TEMP "yazi-theme-dark-$yaziVersion.toml"

if (-not (Test-Path $sourceFlavor)) {
    throw "flavor.toml was not found in the current directory."
}

Write-Host "Downloading the official Yazi $yaziVersion icon definitions..."
Invoke-WebRequest -Uri $themeUrl -OutFile $tempTheme

$base = Get-Content -Raw -Encoding UTF8 $sourceFlavor
$upstream = Get-Content -Raw -Encoding UTF8 $tempTheme

# Keep the custom directory glyphs from the existing flavor.
$baseIconMatch = [regex]::Match($base, '(?ms)^\[icon\]\s*\r?\n(?<body>.*)$')
if (-not $baseIconMatch.Success) {
    throw "The source flavor does not contain an [icon] section."
}

$customDirsMatch = [regex]::Match(
    $baseIconMatch.Groups['body'].Value,
    '(?ms)^dirs\s*=\s*\[.*?^\]\s*'
)
if (-not $customDirsMatch.Success) {
    throw "Could not locate the custom dirs array in the source flavor."
}
$customDirs = $customDirsMatch.Value.TrimEnd()

# Use the complete icon definitions shipped with this exact Yazi version.
$upstreamIconMatch = [regex]::Match($upstream, '(?ms)^\[icon\]\s*\r?\n(?<body>.*)$')
if (-not $upstreamIconMatch.Success) {
    throw "Could not locate [icon] in the official Yazi theme."
}
$iconBody = $upstreamIconMatch.Groups['body'].Value

# Replace upstream directories with the user's existing directory glyphs.
$upstreamDirsMatch = [regex]::Match($iconBody, '(?ms)^dirs\s*=\s*\[.*?^\]\s*')
if (-not $upstreamDirsMatch.Success) {
    throw "Could not locate the official dirs array."
}
$iconBody = $iconBody.Substring(0, $upstreamDirsMatch.Index) +
            $customDirs + "`r`n" +
            $iconBody.Substring($upstreamDirsMatch.Index + $upstreamDirsMatch.Length)

# Make every explicit icon foreground monochrome, without changing any glyphs.
$iconBody = [regex]::Replace(
    $iconBody,
    '(?i)(\bfg\s*=\s*)"(?:#[0-9a-f]{6}|[a-z]+)"',
    '$1"#e5e7eb"'
)

# Replace the old icon section in the flavor with the complete monochrome section.
$iconStart = $base.IndexOf("[icon]")
$finalText = $base.Substring(0, $iconStart) + "[icon]`r`n" + $iconBody.TrimStart()

Set-Content -Path $outputFlavor -Value $finalText -Encoding UTF8

Write-Host ""
Write-Host "Created: $outputFlavor" -ForegroundColor Green
Write-Host "All built-in filename, extension, directory, and condition icons now use #e5e7eb."
Write-Host "Original Nerd Font glyphs and your custom directory glyphs are preserved."
Write-Host "Set your Yazi flavor to this generated flavor file."
