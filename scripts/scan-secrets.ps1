$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot ".." )).Path
$patterns = @(
    'sk-or-[A-Za-z0-9_-]{10,}',
    'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}',
    'BEGIN (RSA|PRIVATE|OPENSSH) PRIVATE KEY',
    '(?i)(password|secret|token|api[_-]?key)\s*=\s*["''](?!test-only-|temporary-test-only-|test-pipeline|demo-)[^$<{][^"'']{8,}["'']'
)

$excluded = @(
    '\\.git\\',
    '\\node_modules\\',
    '\\.venv-cp45\\',
    '\\.venv\\',
    '\\models\\',
    '\\.png$',
    '\\.svg$'
)

$hits = Get-ChildItem -Path $root -Recurse -File -Force | Where-Object {
    $path = $_.FullName
    -not ($excluded | Where-Object { $path -match $_ })
} | Select-String -Pattern $patterns -AllMatches -CaseSensitive:$false

if ($hits) {
    $hits | ForEach-Object { "{0}:{1}: potential secret" -f $_.Path, $_.LineNumber }
    throw "Potential secret detected. Review the lines above."
}

Write-Output "No potential secrets found."
