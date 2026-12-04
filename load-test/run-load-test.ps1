# Load test script for Andes Market API (PowerShell version)
# This script runs a k6 load test against the API

$ErrorActionPreference = "Stop"

Write-Host "`n=== Andes Market Load Test ===`n" -ForegroundColor Green

# Check if k6 is installed
if (-not (Get-Command k6 -ErrorAction SilentlyContinue)) {
    Write-Host "Error: k6 is not installed" -ForegroundColor Red
    Write-Host "Install k6 from: https://k6.io/docs/getting-started/installation/"
    exit 1
}

# Get ALB URL from kubectl
Write-Host "Getting ALB URL from Kubernetes..." -ForegroundColor Yellow
$ALB_URL = kubectl get ingress andes-ingress -n andes-prod -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'

if ([string]::IsNullOrEmpty($ALB_URL)) {
    Write-Host "Error: Could not get ALB URL from ingress" -ForegroundColor Red
    Write-Host "Make sure the ingress is deployed and the ALB is provisioned"
    exit 1
}

Write-Host "ALB URL: http://$ALB_URL`n" -ForegroundColor Green

# Check API health before starting load test
Write-Host "Checking API health..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://$ALB_URL/api/health" -UseBasicParsing -TimeoutSec 10
    if ($response.StatusCode -eq 200) {
        Write-Host "API is healthy`n" -ForegroundColor Green
    }
} catch {
    Write-Host "Warning: API health check failed" -ForegroundColor Red
    Write-Host "Proceeding anyway...`n"
}

# Watch HPA information
Write-Host "Starting HPA monitoring in background..." -ForegroundColor Yellow
Write-Host "Run 'kubectl get hpa -n andes-prod -w' in another terminal to watch scaling`n"

# Run the load test
Write-Host "Starting load test..." -ForegroundColor Green
Write-Host "This will take approximately 5 minutes`n"

$env:API_URL = "http://$ALB_URL"
k6 run k6-load-test.js

Write-Host "`n=== Load Test Complete ===`n" -ForegroundColor Green

Write-Host "Check HPA status:" -ForegroundColor Yellow
kubectl get hpa api-hpa -n andes-prod

Write-Host "`nCheck pod count:" -ForegroundColor Yellow
kubectl get pods -n andes-prod -l app=api

Write-Host "`nResults saved to: load-test-results.json" -ForegroundColor Green
