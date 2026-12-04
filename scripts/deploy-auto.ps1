# Script de Despliegue Automatizado - Andes Market EKS
# Uso: .\deploy-auto.ps1
# Requisitos: AWS CLI configurado, herramientas instaladas

param(
    [switch]$SkipInfra = $false,
    [switch]$SkipImages = $false,
    [switch]$SkipApp = $false
)

$ErrorActionPreference = "Stop"

# Colores
function Write-Step {
    param($Message)
    Write-Host "`n===================================" -ForegroundColor Cyan
    Write-Host "  $Message" -ForegroundColor Cyan
    Write-Host "===================================`n" -ForegroundColor Cyan
}

function Write-Success {
    param($Message)
    Write-Host "OK $Message" -ForegroundColor Green
}

function Write-Info {
    param($Message)
    Write-Host "-> $Message" -ForegroundColor Yellow
}

function Write-Error {
    param($Message)
    Write-Host "ERROR $Message" -ForegroundColor Red
}

# Banner
Write-Host @"

===============================================================
                                                           
   ANDES MARKET - DESPLIEGUE AUTOMATIZADO EN AWS EKS     
                                                           
   Alumno: ConcaFlores                                    
   Proyecto: AP7 - Kubernetes y DevOps                    
                                                           
===============================================================

"@ -ForegroundColor Cyan

# Verificaciones previas
Write-Step "VERIFICACIONES PREVIAS"

Write-Info "Verificando herramientas instaladas..."

try {
    $null = aws --version
    Write-Success "AWS CLI instalado"
} catch {
    Write-Error "AWS CLI no encontrado. Instalar primero."
    exit 1
}

try {
    $null = terraform --version
    Write-Success "Terraform instalado"
} catch {
    Write-Error "Terraform no encontrado. Instalar primero."
    exit 1
}

try {
    $null = kubectl version --client
    Write-Success "kubectl instalado"
} catch {
    Write-Error "kubectl no encontrado. Instalar primero."
    exit 1
}

try {
    $null = helm version
    Write-Success "Helm instalado"
} catch {
    Write-Error "Helm no encontrado. Instalar primero."
    exit 1
}

try {
    $null = docker --version
    Write-Success "Docker instalado"
} catch {
    Write-Error "Docker no encontrado. Instalar primero."
    exit 1
}

# Verificar AWS credentials
Write-Info "Verificando credenciales AWS..."
try {
    $AWS_ACCOUNT_ID = (aws sts get-caller-identity --query Account --output text)
    Write-Success "AWS configurado. Account ID: $AWS_ACCOUNT_ID"
} catch {
    Write-Error "AWS CLI no configurado. Ejecuta 'aws configure' primero."
    exit 1
}

# Confirmar inicio
Write-Host "`nIMPORTANTE:" -ForegroundColor Yellow
Write-Host "   Este script desplegara infraestructura en AWS" -ForegroundColor Yellow
Write-Host "   Costo estimado: ~5 USD por dia activo" -ForegroundColor Yellow
Write-Host "   Region: us-east-1`n" -ForegroundColor Yellow

$confirm = Read-Host "Deseas continuar? (yes/no)"
if ($confirm -ne "yes") {
    Write-Host "Abortado por el usuario."
    exit 0
}

# Ir a la raiz del proyecto
if ($PSScriptRoot) {
    $PROJECT_ROOT = Split-Path -Parent $PSScriptRoot
} else {
    $PROJECT_ROOT = "C:\Users\MATHEW\Desktop\EKS\andes-eks-ConcaFlores"
}
Set-Location $PROJECT_ROOT
Write-Info "Directorio: $PROJECT_ROOT"

# Variables globales
$CLUSTER_NAME = "andes-eks-concaflores"
$AWS_REGION = "us-east-1"
$NAMESPACE = "andes-prod"

# FASE 1: Desplegar Infraestructura
if (-not $SkipInfra) {
    Write-Step "FASE 1: DESPLEGAR INFRAESTRUCTURA CON TERRAFORM"
    
    Set-Location "$PROJECT_ROOT\infra"
    
    Write-Info "Inicializando Terraform..."
    terraform init
    
    Write-Info "Aplicando configuracion (esto tardara ~15-20 minutos)..."
    terraform apply -auto-approve
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Terraform apply fallo"
        exit 1
    }
    
    Write-Success "Infraestructura desplegada"
    
    # Guardar outputs
    terraform output > outputs.txt
    Write-Success "Outputs guardados en infra/outputs.txt"
    
    # Obtener URLs de ECR
    $ECR_API = (terraform output -raw ecr_api_repository_url)
    $ECR_FRONTEND = (terraform output -raw ecr_frontend_repository_url)
    $LB_ROLE_ARN = (terraform output -raw aws_load_balancer_controller_role_arn)
    
    Write-Info "ECR API: $ECR_API"
    Write-Info "ECR Frontend: $ECR_FRONTEND"
    
    Set-Location $PROJECT_ROOT
} else {
    Write-Info "Saltando despliegue de infraestructura (ya existe)"
    Set-Location "$PROJECT_ROOT\infra"
    $ECR_API = (terraform output -raw ecr_api_repository_url)
    $ECR_FRONTEND = (terraform output -raw ecr_frontend_repository_url)
    $LB_ROLE_ARN = (terraform output -raw aws_load_balancer_controller_role_arn)
    Set-Location $PROJECT_ROOT
}

# FASE 2: Configurar kubectl
Write-Step "FASE 2: CONFIGURAR KUBECTL"

Write-Info "Actualizando kubeconfig..."
aws eks update-kubeconfig --name $CLUSTER_NAME --region $AWS_REGION

Write-Info "Verificando conexion al cluster..."
kubectl get nodes

if ($LASTEXITCODE -ne 0) {
    Write-Error "No se pudo conectar al cluster"
    exit 1
}

Write-Success "Conectado al cluster"

# FASE 3: Instalar Complementos
Write-Step "FASE 3: INSTALAR COMPLEMENTOS DEL CLUSTER"

Write-Info "Instalando metrics-server..."
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
Start-Sleep -Seconds 10
kubectl wait --for=condition=available --timeout=300s deployment/metrics-server -n kube-system
Write-Success "metrics-server instalado"

Write-Info "Instalando AWS Load Balancer Controller..."
helm repo add eks https://aws.github.io/eks-charts 2>$null
helm repo update

$helmInstalled = helm list -n kube-system | Select-String "aws-load-balancer-controller"
if ($helmInstalled) {
    Write-Info "AWS Load Balancer Controller ya esta instalado"
} else {
    helm install aws-load-balancer-controller eks/aws-load-balancer-controller `
      -n kube-system `
      --set clusterName=$CLUSTER_NAME `
      --set serviceAccount.create=true `
      --set serviceAccount.name=aws-load-balancer-controller `
      --set "serviceAccount.annotations.eks\.amazonaws\.com/role-arn=$LB_ROLE_ARN"
    
    Start-Sleep -Seconds 10
    kubectl wait --for=condition=available --timeout=300s `
      deployment/aws-load-balancer-controller -n kube-system
}
Write-Success "AWS Load Balancer Controller instalado"

Write-Info "Instalando EBS CSI Driver..."
aws eks create-addon `
  --cluster-name $CLUSTER_NAME `
  --addon-name aws-ebs-csi-driver `
  --region $AWS_REGION 2>$null
Write-Success "EBS CSI Driver configurado"

# FASE 4: Desplegar Base de Datos
Write-Step "FASE 4: DESPLEGAR BASE DE DATOS"

Set-Location "$PROJECT_ROOT\k8s"

Write-Info "Creando namespace..."
kubectl apply -f namespace.yaml

Write-Info "Creando Secret..."
kubectl apply -f db-secret.yaml

Write-Info "Creando StorageClass..."
kubectl apply -f db-storageclass.yaml

Write-Info "Desplegando PostgreSQL..."
kubectl apply -f db-statefulset.yaml

Write-Info "Esperando a que PostgreSQL este listo (puede tardar 2-3 minutos)..."
kubectl wait --for=condition=ready --timeout=300s pod -l app=postgres -n $NAMESPACE

Write-Success "Base de datos desplegada"

Set-Location $PROJECT_ROOT

# FASE 5: Construir y Publicar Imagenes
if (-not $SkipImages) {
    Write-Step "FASE 5: CONSTRUIR Y PUBLICAR IMAGENES"
    
    Write-Info "Login a ECR..."
    aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"
    
    Write-Info "Construyendo imagen de API..."
    Set-Location "$PROJECT_ROOT\apps\api"
    docker build -t "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-api:v1.0.0" .
    
    Write-Info "Publicando imagen de API..."
    docker push "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-api:v1.0.0"
    Write-Success "Imagen de API publicada"
    
    Write-Info "Construyendo imagen de Frontend..."
    Set-Location "$PROJECT_ROOT\apps\frontend"
    docker build -t "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-frontend:v1.0.0" .
    
    Write-Info "Publicando imagen de Frontend..."
    docker push "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-frontend:v1.0.0"
    Write-Success "Imagen de Frontend publicada"
    
    Set-Location $PROJECT_ROOT
} else {
    Write-Info "Saltando construccion de imagenes (ya existen)"
}

# FASE 6: Actualizar Manifiestos
Write-Step "FASE 6: ACTUALIZAR MANIFIESTOS CON ACCOUNT ID"

Write-Info "Reemplazando ACCOUNT_ID en manifiestos..."
(Get-Content "$PROJECT_ROOT\k8s\api-deployment.yaml") -replace 'ACCOUNT_ID', $AWS_ACCOUNT_ID | Set-Content "$PROJECT_ROOT\k8s\api-deployment.yaml"
(Get-Content "$PROJECT_ROOT\k8s\frontend-deployment.yaml") -replace 'ACCOUNT_ID', $AWS_ACCOUNT_ID | Set-Content "$PROJECT_ROOT\k8s\frontend-deployment.yaml"
Write-Success "Manifiestos actualizados"

# FASE 7: Desplegar Aplicacion
if (-not $SkipApp) {
    Write-Step "FASE 7: DESPLEGAR APLICACION"
    
    Set-Location "$PROJECT_ROOT\k8s"
    
    Write-Info "Desplegando ConfigMap..."
    kubectl apply -f api-configmap.yaml
    
    Write-Info "Desplegando API..."
    kubectl apply -f api-deployment.yaml
    
    Write-Info "Desplegando Frontend..."
    kubectl apply -f frontend-deployment.yaml
    
    Write-Info "Desplegando HPA..."
    kubectl apply -f api-hpa.yaml
    
    Write-Info "Desplegando Ingress..."
    kubectl apply -f ingress.yaml
    
    Write-Info "Esperando rollout de API..."
    kubectl rollout status deployment/api -n $NAMESPACE --timeout=5m
    
    Write-Info "Esperando rollout de Frontend..."
    kubectl rollout status deployment/frontend -n $NAMESPACE --timeout=5m
    
    Write-Success "Aplicacion desplegada"
    
    Set-Location $PROJECT_ROOT
} else {
    Write-Info "Saltando despliegue de aplicacion"
}

# FASE 8: Obtener URL
Write-Step "FASE 8: OBTENER URL DE ACCESO"

Write-Info "Esperando a que el ALB este listo (puede tardar 3-5 minutos)..."
Write-Info "Puedes monitorear con: kubectl get ingress -n $NAMESPACE -w"

$retries = 0
$maxRetries = 20
$ALB_URL = ""

while ($retries -lt $maxRetries) {
    try {
        $ALB_URL = (kubectl get ingress andes-ingress -n $NAMESPACE -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' 2>$null)
        if ($ALB_URL) {
            break
        }
    } catch {}
    
    $retries++
    Write-Info "Intento $retries/$maxRetries - Esperando ALB..."
    Start-Sleep -Seconds 15
}

if ($ALB_URL) {
    Write-Success "ALB Provisionado!"
    Write-Host "`n===============================================================" -ForegroundColor Green
    Write-Host "                                                           " -ForegroundColor Green
    Write-Host "   OK DESPLIEGUE COMPLETADO EXITOSAMENTE                   " -ForegroundColor Green
    Write-Host "                                                           " -ForegroundColor Green
    Write-Host "===============================================================`n" -ForegroundColor Green
    
    Write-Host "URLS DE ACCESO:" -ForegroundColor Cyan
    Write-Host "   Frontend:  http://$ALB_URL/" -ForegroundColor White
    Write-Host "   API:       http://$ALB_URL/api/products" -ForegroundColor White
    Write-Host "   Health:    http://$ALB_URL/api/health`n" -ForegroundColor White
    
    Write-Host "COMANDOS UTILES:" -ForegroundColor Cyan
    Write-Host "   Ver pods:      kubectl get pods -n $NAMESPACE" -ForegroundColor White
    Write-Host "   Ver logs API:  kubectl logs -f deployment/api -n $NAMESPACE" -ForegroundColor White
    Write-Host "   Ver HPA:       kubectl get hpa -n $NAMESPACE" -ForegroundColor White
    Write-Host "   Metricas:      kubectl top pods -n $NAMESPACE`n" -ForegroundColor White
    
    Write-Host "PRUEBA DE CARGA:" -ForegroundColor Cyan
    Write-Host "   cd load-test" -ForegroundColor White
    Write-Host "   `$env:API_URL = `"http://$ALB_URL`"" -ForegroundColor White
    Write-Host "   k6 run k6-load-test.js`n" -ForegroundColor White
    
    Write-Host "IMPORTANTE:" -ForegroundColor Yellow
    Write-Host "   Cuando termines, DESTRUYE todo con:" -ForegroundColor Yellow
    Write-Host "   cd scripts" -ForegroundColor White
    Write-Host "   .\destroy-auto.ps1`n" -ForegroundColor White
    
} else {
    Write-Error "El ALB no se provisiono despues de $maxRetries intentos"
    Write-Info "Verifica manualmente con: kubectl get ingress -n $NAMESPACE"
    Write-Info "Puede tardar hasta 5 minutos. Espera y verifica de nuevo."
}

# Resumen final
Write-Step "RESUMEN DEL DESPLIEGUE"

kubectl get nodes
Write-Host ""
kubectl get all -n $NAMESPACE
Write-Host ""
kubectl get ingress -n $NAMESPACE

Write-Host "`nOK Script completado" -ForegroundColor Green
Write-Host "Duracion total: ~30-45 minutos (dependiendo de AWS)" -ForegroundColor Gray
