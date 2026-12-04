#!/bin/bash

# Destroy script for EKS cluster
# This script cleans up all resources before running terraform destroy

set -e

CLUSTER_NAME="andes-eks-concaflores"
AWS_REGION="us-east-1"
NAMESPACE="andes-prod"

echo "=== EKS Cluster Destroy Script ==="
echo ""
echo "⚠️  WARNING: This will delete all resources in the cluster!"
echo ""
read -p "Are you sure you want to continue? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Aborted."
    exit 0
fi

# Update kubeconfig
echo "1. Updating kubeconfig..."
aws eks update-kubeconfig --name $CLUSTER_NAME --region $AWS_REGION || echo "Cluster may not exist"
echo ""

# Delete application resources
echo "2. Deleting application resources..."
kubectl delete ingress --all -n $NAMESPACE --timeout=5m || echo "No ingress found"
kubectl delete hpa --all -n $NAMESPACE || echo "No HPA found"
kubectl delete deployment --all -n $NAMESPACE || echo "No deployments found"
kubectl delete statefulset --all -n $NAMESPACE || echo "No statefulsets found"
kubectl delete service --all -n $NAMESPACE || echo "No services found"
kubectl delete pvc --all -n $NAMESPACE || echo "No PVCs found"
echo "✓ Application resources deleted"
echo ""

# Wait for ALB to be deleted
echo "3. Waiting for ALB to be deleted..."
sleep 60
echo "✓ ALB should be deleted"
echo ""

# Delete namespace
echo "4. Deleting namespace..."
kubectl delete namespace $NAMESPACE --timeout=5m || echo "Namespace not found"
echo "✓ Namespace deleted"
echo ""

# Check for any remaining Load Balancers
echo "5. Checking for remaining Load Balancers..."
aws elbv2 describe-load-balancers --region $AWS_REGION --query "LoadBalancers[?contains(LoadBalancerName, 'k8s-') || contains(LoadBalancerName, 'andes')].LoadBalancerArn" --output text | while read LB_ARN; do
    if [ ! -z "$LB_ARN" ]; then
        echo "  Found orphaned Load Balancer: $LB_ARN"
        echo "  Deleting..."
        aws elbv2 delete-load-balancer --load-balancer-arn "$LB_ARN" --region $AWS_REGION || echo "  Failed to delete"
    fi
done
echo "✓ Load Balancers checked"
echo ""

# Check for any remaining Security Groups created by ALB controller
echo "6. Checking for ALB Security Groups..."
VPC_ID=$(aws eks describe-cluster --name $CLUSTER_NAME --region $AWS_REGION --query "cluster.resourcesVpcConfig.vpcId" --output text 2>/dev/null || echo "")
if [ ! -z "$VPC_ID" ]; then
    aws ec2 describe-security-groups --region $AWS_REGION --filters "Name=vpc-id,Values=$VPC_ID" "Name=tag:elbv2.k8s.aws/cluster,Values=$CLUSTER_NAME" --query "SecurityGroups[].GroupId" --output text | while read SG_ID; do
        if [ ! -z "$SG_ID" ]; then
            echo "  Found ALB Security Group: $SG_ID"
            echo "  Deleting..."
            aws ec2 delete-security-group --group-id "$SG_ID" --region $AWS_REGION || echo "  Failed to delete (may have dependencies)"
        fi
    done
fi
echo "✓ Security Groups checked"
echo ""

# Check for orphaned EBS volumes
echo "7. Checking for orphaned EBS volumes..."
aws ec2 describe-volumes --region $AWS_REGION --filters "Name=tag:kubernetes.io/cluster/$CLUSTER_NAME,Values=owned" --query "Volumes[?State=='available'].VolumeId" --output text | while read VOL_ID; do
    if [ ! -z "$VOL_ID" ]; then
        echo "  Found orphaned volume: $VOL_ID"
        echo "  Deleting..."
        aws ec2 delete-volume --volume-id "$VOL_ID" --region $AWS_REGION || echo "  Failed to delete"
    fi
done
echo "✓ EBS Volumes checked"
echo ""

# Now run Terraform destroy
echo "8. Running Terraform destroy..."
cd ../infra
terraform destroy -auto-approve
echo "✓ Terraform resources destroyed"
echo ""

# Final verification
echo "9. Final verification..."
echo ""
echo "Checking for remaining resources:"
echo ""

# Check EKS cluster
echo "EKS Cluster:"
aws eks describe-cluster --name $CLUSTER_NAME --region $AWS_REGION 2>&1 | grep -q "ResourceNotFoundException" && echo "  ✓ Cluster deleted" || echo "  ⚠️  Cluster still exists"
echo ""

# Check Load Balancers
echo "Load Balancers:"
LB_COUNT=$(aws elbv2 describe-load-balancers --region $AWS_REGION --query "LoadBalancers[?contains(LoadBalancerName, 'k8s-') || contains(LoadBalancerName, 'andes')] | length(@)" --output text)
if [ "$LB_COUNT" -eq "0" ]; then
    echo "  ✓ No Load Balancers found"
else
    echo "  ⚠️  Found $LB_COUNT Load Balancer(s)"
fi
echo ""

# Check NAT Gateway
echo "NAT Gateway:"
NAT_COUNT=$(aws ec2 describe-nat-gateways --region $AWS_REGION --filter "Name=tag:Proyecto,Values=AP7" --query "NatGateways[?State!='deleted'] | length(@)" --output text)
if [ "$NAT_COUNT" -eq "0" ]; then
    echo "  ✓ No NAT Gateways found"
else
    echo "  ⚠️  Found $NAT_COUNT NAT Gateway(s) - these may take a few minutes to delete"
fi
echo ""

# Check EBS Volumes
echo "EBS Volumes:"
VOL_COUNT=$(aws ec2 describe-volumes --region $AWS_REGION --filters "Name=tag:Proyecto,Values=AP7" --query "Volumes[?State!='deleting'] | length(@)" --output text)
if [ "$VOL_COUNT" -eq "0" ]; then
    echo "  ✓ No EBS Volumes found"
else
    echo "  ⚠️  Found $VOL_COUNT EBS Volume(s)"
fi
echo ""

echo "=== Destroy Complete ==="
echo ""
echo "⚠️  IMPORTANT: Check AWS Console to verify all resources are deleted:"
echo "  - EC2 > Load Balancers"
echo "  - VPC > NAT Gateways"
echo "  - EC2 > Volumes"
echo "  - EKS > Clusters"
echo ""
echo "If any resources remain, delete them manually to avoid charges."
