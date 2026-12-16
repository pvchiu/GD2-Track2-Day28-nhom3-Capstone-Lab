$ErrorActionPreference = "Stop"

$required = @(
    "observability/prometheus/prometheus.yml",
    "observability/prometheus/slo.yaml",
    "observability/grafana/dashboards/day28.json",
    "observability/langfuse/README.md",
    "tests/test_acceptance.py",
    "tests/helpers.py",
    "evidence/README.md"
)

foreach ($relative in $required) {
    $path = Join-Path (Get-Location) $relative
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Missing required file: $relative"
    }
    Write-Output "OK $relative"
}

Get-Content -Raw "observability/grafana/dashboards/day28.json" | ConvertFrom-Json | Out-Null
Write-Output "OK Grafana dashboard JSON"
