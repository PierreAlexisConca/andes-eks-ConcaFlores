#!/bin/bash

# Load test script for Andes Market API
# This script runs a k6 load test against the API

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Andes Market Load Test ===${NC}\n"

# Check if k6 is installed
if ! command -v k6 &> /dev/null; then
    echo -e "${RED}Error: k6 is not installed${NC}"
    echo "Install k6 from: https://k6.io/docs/getting-started/installation/"
    exit 1
fi

# Get ALB URL from kubectl
echo -e "${YELLOW}Getting ALB URL from Kubernetes...${NC}"
ALB_URL=$(kubectl get ingress andes-ingress -n andes-prod -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

if [ -z "$ALB_URL" ]; then
    echo -e "${RED}Error: Could not get ALB URL from ingress${NC}"
    echo "Make sure the ingress is deployed and the ALB is provisioned"
    exit 1
fi

echo -e "${GREEN}ALB URL: http://${ALB_URL}${NC}\n"

# Check API health before starting load test
echo -e "${YELLOW}Checking API health...${NC}"
HEALTH_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://${ALB_URL}/api/health")

if [ "$HEALTH_STATUS" != "200" ]; then
    echo -e "${RED}Warning: API health check failed (HTTP ${HEALTH_STATUS})${NC}"
    echo "Proceeding anyway..."
else
    echo -e "${GREEN}API is healthy${NC}\n"
fi

# Watch HPA in background
echo -e "${YELLOW}Starting HPA monitoring in background...${NC}"
echo "Run 'kubectl get hpa -n andes-prod -w' in another terminal to watch scaling"
echo ""

# Run the load test
echo -e "${GREEN}Starting load test...${NC}"
echo "This will take approximately 5 minutes"
echo ""

export API_URL="http://${ALB_URL}"
k6 run k6-load-test.js

echo ""
echo -e "${GREEN}=== Load Test Complete ===${NC}"
echo ""
echo -e "${YELLOW}Check HPA status:${NC}"
kubectl get hpa api-hpa -n andes-prod

echo ""
echo -e "${YELLOW}Check pod count:${NC}"
kubectl get pods -n andes-prod -l app=api

echo ""
echo -e "${GREEN}Results saved to: load-test-results.json${NC}"
