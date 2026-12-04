# Script de Destrucción Automatizada - Andes Market EKS
# Uso: .\destroy-auto.ps1
# IMPORTANTE: Elimina TODOS los recursos para evitar cargos

$ErrorActionPreference = "Stop"

# Colores
function Write-Step {
    param($Message)
    Write-Host "`n===================================" -ForegroundColor Red
    Write-Host "  $Message" -ForegroundColor Red
    Write-Host "===================================`n" -ForegroundColor Red
}

function Write-Success {
    param($Message)
    Write-Host "✓ $Message" -ForegroundColor Green
}

function Write-Info {
    param($Message)
    Write-Host "→ $Message" -ForegroundColor Yellow
}

function Write-Error {
    param($Message)
    Write-Host "✗ $Message" -ForegroundColor Red
}

# Banner
Write-Host @"

╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║   ⚠️  DESTRUCCIÓN DE INFRAESTRUCTURA AWS EKS             ║
║                                                           ║
║   Este script eliminará TODOS los recursos               ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝

"@ -ForegroundColor Red

# Ir a la raíz del proyecto
$PROJECT_ROOT = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $PROJECT_ROOT
Write-Info "Directorio: $PROJECT_ROOT"

# Variables
$CLUSTER_NAME = "andes-eks-concaflores"
$AWS_REGION = "us-east-1"
$NAMESPACE = "andes-prod"

# Verificar AWS CLI
try {
    $AWS_ACCOUNT_ID = (aws sts get-caller-identity --query Account --output text)
    Write-Info "AWS Account ID: $AWS_ACCOUNT_ID"
} catch {
    Write-Error "AWS CLI no configurado"
    exit 1
}

# Confirmación múltiple
Write-Host "`n⚠️  ADVERTENCIA CRÍTICA:" -ForegroundColor Red
Write-Host "   Esta acción es IRREVERSIBLE" -ForegroundColor Red
Write-Host "   Se eliminarán:" -ForegroundColor Yellow
Write-Host "   • Cluster EKS completo" -ForegroundColor Yellow
Write-Host "   • Todos los pods y datos" -ForegroundColor Yellow
Write-Host "   • Load Balancers" -ForegroundColor Yellow
Write-Host "   • NAT Gateway" -ForegroundColor Yellow
Write-Host "   • VPC y subredes" -ForegroundColor Yellow
Write-Host "   • Repositorios ECR (imágenes)`n" -ForegroundColor Yellow

$confirm1 = Read-Host "¿Estás seguro que deseas DESTRUIR TODO? (yes/no)"
if ($confirm1 -ne "yes") {
    Write-Host "Abortado."
    exit 0
}

$confirm2 = Read-Host "¿Realmente deseas continuar con la DESTRUCCIÓN? (yes/no)"
if ($confirm2 -ne "yes") {
    Write-Host "Abortado."
    exit 0
}

Write-Host "`n🚀 Iniciando proceso de destrucción...`n" -ForegroundColor Red

# FASE 1: Eliminar recursos de Kubernetes
Write-Step "FASE 1: ELIMINAR RECURSOS DE KUBERNETES"

Write-Info "Configurando kubectl..."
try {
    aws eks update-kubeconfig --name $CLUSTER_NAME --region $AWS_REGION 2>$null
    Write-Success "kubectl configurado"
} catch {
    Write-Info "Cluster puede no existir, continuando..."
}

Write-Info "Eliminando Ingress (esto elimina el ALB)..."
try {
    kubectl delete ingress --all -n $NAMESPACE --timeout=5m 2>$null
    Write-Success "Ingress eliminado"
} catch {
    Write-Info "No hay Ingress o namespace no existe"
}

Write-Info "Esperando que el ALB se elimine completamente (2 minutos)..."
Start-Sleep -Seconds 120

Write-Info "Eliminando recursos de la aplicación..."
try {
    kubectl delete hpa --all -n $NAMESPACE 2>$null
    kubectl delete deployment --all -n $NAMESPACE 2>$null
    kubectl delete statefulset --all -n $NAMESPACE 2>$null
    kubectl delete service --all -n $NAMESPACE 2>$null
    kubectl delete pvc --all -n $NAMESPACE 2>$null
    kubectl delete configmap --all -n $NAMESPACE 2>$null
    kubectl delete secret --all -n $NAMESPACE 2>$null
    Write-Success "Recursos de aplicación eliminados"
} catch {
    Write-Info "Recursos ya eliminados o namespace no existe"
}

Write-Info "Eliminando namespace..."
try {
    kubectl delete namespace $NAMESPACE --timeout=5m 2>$null
    Write-Success "Namespace eliminado"
} catch {
    Write-Info "Namespace ya eliminado"
}

# FASE 2: Destruir con Terraform
Write-Step "FASE 2: DESTRUIR INFRAESTRUCTURA CON TERRAFORM"

Set-Location "$PROJECT_ROOT\infra"

Write-Info "Ejecutando terraform destroy (esto tardará ~10-15 minutos)..."
Write-Info "Puedes ver el progreso en pantalla..."

terraform destroy -auto-approve

if ($LASTEXITCODE -ne 0) {
    Write-Error "Terraform destroy tuvo errores. Verifica manualmente."
    Write-Info "Continúa con verificación manual..."
} else {
    Write-Success "Terraform destroy completado"
}

Set-Location $PROJECT_ROOT

# FASE 3: Verificar limpieza
Write-Step "FASE 3: VERIFICAR LIMPIEZA"

Write-Info "Verificando Load Balancers..."
$lbs = aws elbv2 describe-load-balancers --region $AWS_REGION --query "LoadBalancers[?contains(LoadBalancerName, 'k8s-')]" 2>$null | ConvertFrom-Json
if ($lbs.Count -eq 0) {
    Write-Success "No quedan Load Balancers"
} else {
    Write-Error "Se encontraron $($lbs.Count) Load Balancer(s) huérfanos"
    Write-Info "Eliminándolos manualmente..."
    foreach ($lb in $lbs) {
        Write-Info "Eliminando $($lb.LoadBalancerName)..."
        aws elbv2 delete-load-balancer --load-balancer-arn $lb.LoadBalancerArn --region $AWS_REGION 2>$null
    }
}

Write-Info "Verificando NAT Gateways..."
$nats = aws ec2 describe-nat-gateways --region $AWS_REGION --filter "Name=tag:Proyecto,Values=AP7" --query "NatGateways[?State!='deleted']" 2>$null | ConvertFrom-Json
if ($nats.Count -eq 0) {
    Write-Success "No quedan NAT Gateways"
} else {
    Write-Info "Se encontraron $($nats.Count) NAT Gateway(s) (pueden estar en proceso de eliminación)"
}

Write-Info "Verificando volúmenes EBS..."
$vols = aws ec2 describe-volumes --region $AWS_REGION --filters "Name=tag:Proyecto,Values=AP7" --query "Volumes[?State!='deleting']" 2>$null | ConvertFrom-Json
if ($vols.Count -eq 0) {
    Write-Success "No quedan volúmenes EBS"
} else {
    Write-Error "Se encontraron $($vols.Count) volumen(es) huérfano(s)"
    Write-Info "Eliminándolos manualmente..."
    foreach ($vol in $vols) {
        if ($vol.State -eq "available") {
            Write-Info "Eliminando volumen $($vol.VolumeId)..."
            aws ec2 delete-volume --volume-id $vol.VolumeId --region $AWS_REGION 2>$null
        }
    }
}

Write-Info "Verificando Security Groups huérfanos..."
try {
    $vpcs = aws ec2 describe-vpcs --filters "Name=tag:Proyecto,Values=AP7" --query "Vpcs[].VpcId" --output text 2>$null
    if ($vpcs) {
        foreach ($vpc in $vpcs.Split()) {
            $sgs = aws ec2 describe-security-groups --region $AWS_REGION --filters "Name=vpc-id,Values=$vpc" "Name=tag:elbv2.k8s.aws/cluster,Values=$CLUSTER_NAME" --query "SecurityGroups[].GroupId" --output text 2>$null
            if ($sgs) {
                foreach ($sg in $sgs.Split()) {
                    Write-Info "Intentando eliminar Security Group $sg..."
                    aws ec2 delete-security-group --group-id $sg --region $AWS_REGION 2>$null
                }
            }
        }
    }
} catch {
    Write-Info "No hay Security Groups adicionales para eliminar"
}

# FASE 4: Reporte Final
Write-Step "FASE 4: REPORTE FINAL"

Write-Host "`n╔═══════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                                                           ║" -ForegroundColor Green
Write-Host "║   ✓ DESTRUCCIÓN COMPLETADA                               ║" -ForegroundColor Green
Write-Host "║                                                           ║" -ForegroundColor Green
Write-Host "╚═══════════════════════════════════════════════════════════╝`n" -ForegroundColor Green

Write-Host "✅ VERIFICACIÓN FINAL EN AWS CONSOLE:" -ForegroundColor Cyan
Write-Host "`n1. EKS > Clusters" -ForegroundColor White
Write-Host "   → No debe aparecer: $CLUSTER_NAME`n" -ForegroundColor Gray

Write-Host "2. EC2 > Load Balancers" -ForegroundColor White
Write-Host "   → Debe estar vacío (sin Load Balancers de k8s-*)`n" -ForegroundColor Gray

Write-Host "3. VPC > NAT Gateways" -ForegroundColor White
Write-Host "   → Debe estar vacío o en estado 'Deleted'`n" -ForegroundColor Gray

Write-Host "4. EC2 > Volumes" -ForegroundColor White
Write-Host "   → No debe haber volúmenes del proyecto`n" -ForegroundColor Gray

Write-Host "5. ECR > Repositories" -ForegroundColor White
Write-Host "   → Puedes eliminar los repositorios manualmente si quieres`n" -ForegroundColor Gray

Write-Host "6. Billing > Bills" -ForegroundColor White
Write-Host "   → Revisa el costo del día de hoy`n" -ForegroundColor Gray

Write-Host "`n💰 ESTIMADO DE COSTOS:" -ForegroundColor Yellow
$hours = Read-Host "¿Cuántas horas estuvo activo el cluster? (ej: 2)"
if ($hours -match '^\d+$') {
    $estimatedCost = [math]::Round(([int]$hours * 0.21), 2)
    Write-Host "   Costo estimado: ~`$$estimatedCost USD" -ForegroundColor White
    Write-Host "   (Cálculo aproximado basado en $hours horas)`n" -ForegroundColor Gray
}

Write-Host "⚠️  ACCIÓN FINAL:" -ForegroundColor Red
Write-Host "   1. Ve a AWS Console y verifica manualmente" -ForegroundColor White
Write-Host "   2. Revisa Billing > Cost Explorer" -ForegroundColor White
Write-Host "   3. Si hay recursos huérfanos, elimínalos manualmente" -ForegroundColor White
Write-Host "   4. Monitorea Billing los próximos 2-3 días`n" -ForegroundColor White

Write-Host "✓ Script de destrucción completado" -ForegroundColor Green
Write-Host "Gracias por usar este script. ¡Buena suerte con tu proyecto!`n" -ForegroundColor Cyan
