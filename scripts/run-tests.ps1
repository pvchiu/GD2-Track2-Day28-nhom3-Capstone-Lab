param(
    [switch]$Integration
)

$ErrorActionPreference = "Stop"

if ($Integration) {
    $env:RUN_INTEGRATION = "1"
}

python -m pytest tests -q
