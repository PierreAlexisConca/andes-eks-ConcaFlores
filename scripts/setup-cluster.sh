#!/bin/bash

# Setup script for EKS cluster after Terraform apply
# This script installs necessary cluster add-ons

set -e

CLUSTER_NAME="andes-eks-concaflores"
AWS_REGION="us-east-1"
NAMESPACE="andes-prod"

echo "=== EKS Cluster Setup Script ==="
echo ""

# Update kubeconfig
echo "1. Updating kubeconfig..."
aws eks update-kubeconfig --name $CLUSTER_NAME --region $AWS_REGION
echo "✓ Kubeconfig updated"
echo ""

# Verify cluster access
echo "2. Verifying cluster access..."
kubectl cluster-info
kubectl get nodes
echo ""

# Install metrics-server
echo "3. Installing metrics-server..."
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
echo "✓ Metrics-server installed"
echo ""

# Wait for metrics-server to be ready
echo "4. Waiting for metrics-server to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/metrics-server -n kube-system
echo "✓ Metrics-server is ready"
echo ""

# Install AWS Load Balancer Controller
echo "5. Installing AWS Load Balancer Controller..."

# Add Helm repo
helm repo add eks https://aws.github.io/eks-charts
helm repo update

# Get cluster OIDC issuer
OIDC_ISSUER=$(aws eks describe-cluster --name $CLUSTER_NAME --region $AWS_REGION --query "cluster.identity.oidc.issuer" --output text | sed 's|https://||')
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo "  - OIDC Issuer: $OIDC_ISSUER"
echo "  - AWS Account: $AWS_ACCOUNT_ID"

# Install controller
helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=$CLUSTER_NAME \
  --set serviceAccount.create=true \
  --set serviceAccount.name=aws-load-balancer-controller \
  --set serviceAccount.annotations."eks\.amazonaws\.com/role-arn"="arn:aws:iam::${AWS_ACCOUNT_ID}:role/andes-eks-concaflores-aws-lb-controller"

echo "✓ AWS Load Balancer Controller installed"
echo ""

# Install EBS CSI Driver
echo "6. Installing EBS CSI Driver..."

# Check if add-on already exists
if aws eks describe-addon --cluster-name $CLUSTER_NAME --addon-name aws-ebs-csi-driver --region $AWS_REGION 2>/dev/null; then
    echo "  EBS CSI Driver add-on already installed"
else
    aws eks create-addon \
      --cluster-name $CLUSTER_NAME \
      --addon-name aws-ebs-csi-driver \
      --region $AWS_REGION \
      --resolve-conflicts OVERWRITE || echo "  Failed to create add-on, may already exist"
fi

echo "✓ EBS CSI Driver configured"
echo ""

# Wait for all system pods to be ready
echo "7. Waiting for all system components to be ready..."
sleep 30
kubectl get pods -n kube-system
echo ""

# Create namespace and apply manifests
echo "8. Creating namespace and applying manifests..."
kubectl apply -f ../k8s/namespace.yaml
kubectl apply -f ../k8s/db-secret.yaml
kubectl apply -f ../k8s/db-storageclass.yaml
kubectl apply -f ../k8s/db-statefulset.yaml
echo "✓ Database manifests applied"
echo ""

# Wait for database to be ready
echo "9. Waiting for database to be ready..."
kubectl wait --for=condition=ready --timeout=300s pod -l app=postgres -n $NAMESPACE
echo "✓ Database is ready"
echo ""

# Apply API and Frontend manifests
echo "10. Applying API and Frontend manifests..."
kubectl apply -f ../k8s/api-configmap.yaml

# Note: Image URLs need to be updated before applying
echo ""
echo "⚠️  IMPORTANT: Update the image URLs in the following files before deploying:"
echo "   - k8s/api-deployment.yaml"
echo "   - k8s/frontend-deployment.yaml"
echo ""
echo "Replace 'ACCOUNT_ID' with your AWS account ID: $AWS_ACCOUNT_ID"
echo ""
read -p "Press enter when ready to continue..."

kubectl apply -f ../k8s/api-deployment.yaml
kubectl apply -f ../k8s/frontend-deployment.yaml
kubectl apply -f ../k8s/api-hpa.yaml
kubectl apply -f ../k8s/ingress.yaml
echo "✓ Application manifests applied"
echo ""

# Wait for deployments
echo "11. Waiting for deployments to be ready..."
kubectl rollout status deployment/api -n $NAMESPACE --timeout=5m
kubectl rollout status deployment/frontend -n $NAMESPACE --timeout=5m
echo "✓ Deployments are ready"
echo ""

# Get ALB URL
echo "12. Getting ALB URL..."
echo "Waiting for ALB to be provisioned (this may take 2-3 minutes)..."
sleep 60

ALB_URL=$(kubectl get ingress andes-ingress -n $NAMESPACE -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

if [ -z "$ALB_URL" ]; then
    echo "⚠️  ALB URL not available yet. Check again with:"
    echo "   kubectl get ingress -n $NAMESPACE"
else
    echo "✓ ALB URL: http://$ALB_URL"
    echo ""
    echo "  Frontend: http://$ALB_URL/"
    echo "  API:      http://$ALB_URL/api/products"
    echo "  Health:   http://$ALB_URL/api/health"
fi
echo ""

# Summary
echo "=== Setup Complete ==="
echo ""
echo "Cluster Status:"
kubectl get all -n $NAMESPACE
echo ""
echo "To monitor HPA:"
echo "  kubectl get hpa -n $NAMESPACE -w"
echo ""
echo "To view logs:"
echo "  kubectl logs -f deployment/api -n $NAMESPACE"
echo "  kubectl logs -f deployment/frontend -n $NAMESPACE"
echo ""
echo "To run load test:"
echo "  cd ../load-test && ./run-load-test.sh"
