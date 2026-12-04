# MANUAL OFICIAL - Despliegue en AWS EKS (Cuenta Personal)

**Alumno:** Pierre Alexis Conca Flores  
**Proyecto:** Andes Market - Práctica S09 AP7  
**Fecha:** Diciembre 2026

---

## 📋 ÍNDICE

1. [Configuración Inicial de AWS](#paso-1-configuración-inicial-de-aws)
2. [Instalar Herramientas en tu PC](#paso-2-instalar-herramientas-en-tu-pc)
3. [Configurar Credenciales AWS](#paso-3-configurar-credenciales-aws)
4. [Verificar Instalaciones](#paso-4-verificar-instalaciones)
5. [Desplegar con Script Automático](#paso-5-desplegar-con-script-automático)
6. [Probar la Aplicación](#paso-6-probar-la-aplicación)
7. [Prueba de Carga y HPA](#paso-7-prueba-de-carga-y-hpa)
8. [Capturar Evidencias](#paso-8-capturar-evidencias)
9. [Destruir Todo](#paso-9-destruir-todo)
10. [Troubleshooting](#troubleshooting)

---

## ⏱️ TIEMPO ESTIMADO TOTAL: 2-3 horas

- Configuración inicial: 30 minutos
- Despliegue automático: 30-45 minutos
- Pruebas y evidencias: 30 minutos
- Destrucción: 10 minutos

---

## 💰 COSTO ESTIMADO

- **~$5 USD por día** con todo encendido
- **Recomendación:** Crear, probar, capturar evidencias y destruir en el mismo día

---

# PASO 1: Configuración Inicial de AWS

## 1.1 Crear Usuario IAM con Permisos Administrativos

Ya tienes cuenta de AWS. Ahora necesitas crear un usuario con permisos para trabajar desde tu PC.

### 1.1.1 Iniciar Sesión en AWS Console

1. Ve a: https://console.aws.amazon.com
2. Ingresa con tu email y contraseña de la cuenta nueva
3. Verás el **Dashboard de AWS**

### 1.1.2 Ir al Servicio IAM

1. En la barra de búsqueda superior, escribe: **IAM**
2. Click en **IAM** (Identity and Access Management)
3. Llegarás a la página principal de IAM

### 1.1.3 Crear Usuario

1. En el menú izquierdo, click en **Users** (Usuarios)
2. Click en botón naranja **Create user** (Crear usuario)
3. Rellena:
   - **User name:** `terraform-user`
   - ✅ Marcar: **Provide user access to the AWS Management Console** (opcional)
   - Click **Next**

4. **Set permissions** (Permisos):
   - Selecciona: **Attach policies directly**
   - En la barra de búsqueda, escribe: `AdministratorAccess`
   - ✅ Marca la política **AdministratorAccess**
   - Click **Next**

5. **Review and create**:
   - Click **Create user**

### 1.1.4 Crear Access Keys (Llaves de Acceso)

1. Click en el usuario recién creado (`terraform-user`)
2. Click en la pestaña **Security credentials**
3. Scroll down hasta **Access keys**
4. Click en **Create access key**
5. Selecciona: **Command Line Interface (CLI)**
6. ✅ Marca: "I understand the above recommendation..."
7. Click **Next**
8. (Opcional) Description: `Terraform EKS deployment`
9. Click **Create access key**

### 1.1.5 ⚠️ GUARDAR CREDENCIALES (IMPORTANTE)

Verás algo como esto:

```
Access key ID:     AKIAIOSFODNN7EXAMPLE
Secret access key: wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
```

**🔴 COPIA Y GUARDA ESTAS LLAVES EN UN LUGAR SEGURO**

**NO las compartas con nadie**  
**NO las subas a GitHub**  
**Esta es la ÚNICA VEZ que verás la Secret Key**

📝 **Cópialas en un archivo temporal:**

```powershell
notepad C:\Users\MATHEW\Desktop\aws-credentials-temp.txt
```

Pega esto y rellena con tus valores:

```
AWS_ACCESS_KEY_ID=AKIAIOSFODNN7EXAMPLE
AWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
AWS_REGION=us-east-1
```

10. Click **Done**

---

## 1.2 Verificar Región AWS

**IMPORTANTE:** Toda la práctica se hace en la región **us-east-1** (N. Virginia)

1. En la esquina superior derecha de AWS Console, verás la región actual
2. Click en el nombre de la región
3. Selecciona: **US East (N. Virginia) us-east-1**

---

# PASO 2: Instalar Herramientas en tu PC

Necesitas instalar 5 herramientas. Te muestro la forma más fácil.

## 2.1 Verificar si ya están instaladas

Abre **PowerShell** y ejecuta:

```powershell
aws --version
terraform --version
kubectl version --client
helm version
docker --version
```

Si alguna dice "no se reconoce", instálala siguiendo los pasos de abajo.

---

## 2.2 Instalar AWS CLI v2

### Opción A: Descargar instalador oficial

1. Ve a: https://awscli.amazonaws.com/AWSCLIV2.msi
2. Ejecuta el instalador descargado
3. Click **Next > Next > Install**
4. Cierra y reabre PowerShell

### Opción B: Con Chocolatey (si lo tienes)

```powershell
choco install awscli -y
```

**Verificar:**

```powershell
aws --version
```

Debe mostrar algo como: `aws-cli/2.x.x`

---

## 2.3 Instalar Terraform

### Opción A: Descargar oficial

1. Ve a: https://www.terraform.io/downloads
2. Descarga **Windows AMD64**
3. Descomprime el archivo `terraform.exe`
4. Muévelo a: `C:\Program Files\Terraform\`
5. Agregar al PATH:

```powershell
$env:Path += ";C:\Program Files\Terraform"
[Environment]::SetEnvironmentVariable("Path", $env:Path, [System.EnvironmentVariableTarget]::Machine)
```

### Opción B: Con Chocolatey

```powershell
choco install terraform -y
```

**Verificar:**

```powershell
terraform --version
```

Debe mostrar: `Terraform v1.x.x`

---

## 2.4 Instalar kubectl

### Opción A: Descargar oficial

```powershell
curl.exe -LO "https://dl.k8s.io/release/v1.31.0/bin/windows/amd64/kubectl.exe"
Move-Item .\kubectl.exe "C:\Program Files\kubectl.exe"
$env:Path += ";C:\Program Files"
```

### Opción B: Con Chocolatey

```powershell
choco install kubernetes-cli -y
```

**Verificar:**

```powershell
kubectl version --client
```

---

## 2.5 Instalar Helm

### Opción A: Descargar oficial

1. Ve a: https://github.com/helm/helm/releases
2. Descarga **helm-v3.x.x-windows-amd64.zip**
3. Descomprime y mueve `helm.exe` a `C:\Program Files\`

### Opción B: Con Chocolatey

```powershell
choco install kubernetes-helm -y
```

**Verificar:**

```powershell
helm version
```

---

## 2.6 Docker Desktop (si no lo tienes)

1. Ve a: https://www.docker.com/products/docker-desktop/
2. Descarga **Docker Desktop for Windows**
3. Instala y reinicia tu PC
4. Abre Docker Desktop y espera a que inicie

**Verificar:**

```powershell
docker --version
```

---

# PASO 3: Configurar Credenciales AWS

Ahora vamos a configurar AWS CLI con las credenciales del usuario IAM que creaste.

## 3.1 Configurar con AWS Configure

Abre **PowerShell** y ejecuta:

```powershell
aws configure
```

Te pedirá 4 cosas:

```
AWS Access Key ID [None]: PEGA_TU_ACCESS_KEY_AQUI
AWS Secret Access Key [None]: PEGA_TU_SECRET_KEY_AQUI
Default region name [None]: us-east-1
Default output format [None]: json
```

## 3.2 Verificar Configuración

```powershell
aws sts get-caller-identity
```

Debe mostrar algo como:

```json
{
    "UserId": "AIDAIOSFODNN7EXAMPLE",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/terraform-user"
}
```

**✅ Si ves esto, las credenciales están bien configuradas!**

---

# PASO 4: Verificar Instalaciones

Ejecuta este comando para verificar que TODO esté instalado:

```powershell
Write-Host "=== VERIFICACION DE HERRAMIENTAS ===" -ForegroundColor Cyan
Write-Host ""

Write-Host "1. AWS CLI:" -ForegroundColor Yellow
aws --version

Write-Host "`n2. Terraform:" -ForegroundColor Yellow
terraform --version

Write-Host "`n3. kubectl:" -ForegroundColor Yellow
kubectl version --client --short

Write-Host "`n4. Helm:" -ForegroundColor Yellow
helm version --short

Write-Host "`n5. Docker:" -ForegroundColor Yellow
docker --version

Write-Host "`n6. AWS Credentials:" -ForegroundColor Yellow
aws sts get-caller-identity
```

**Todos deben responder sin errores.** Si alguno falla, vuelve a instalarlo.

---

# PASO 5: Desplegar con Script Automático

¡Ahora sí! Vamos a desplegar toda la infraestructura automáticamente.

## 5.1 Ir al Proyecto

```powershell
cd C:\Users\MATHEW\Desktop\EKS\andes-eks-ConcaFlores
```

## 5.2 Verificar Docker Desktop

**IMPORTANTE:** Docker Desktop debe estar corriendo.

1. Abre **Docker Desktop** desde el menú inicio
2. Espera a que diga "Engine running" (esquina inferior izquierda)

## 5.3 Ejecutar Script de Despliegue

```powershell
.\scripts\deploy-auto.ps1
```

### ¿Qué hace este script?

El script ejecuta 8 fases automáticamente:

```
FASE 1: Crear VPC, subredes, NAT Gateway (~5 min)
FASE 2: Crear EKS Cluster y node group (~15 min)
FASE 3: Instalar metrics-server, Load Balancer Controller (~3 min)
FASE 4: Desplegar PostgreSQL (~2 min)
FASE 5: Construir y subir imágenes Docker a ECR (~5 min)
FASE 6: Actualizar manifiestos con tu Account ID
FASE 7: Desplegar Frontend, API, HPA, Ingress (~5 min)
FASE 8: Obtener URL del Load Balancer (~3 min)
```

**Tiempo total: 30-45 minutos**

### Durante la Ejecución

- ☕ **NO cierres PowerShell**
- ☕ **NO apagues Docker Desktop**
- ☕ Puedes ir por un café, esto tarda

Verás mensajes como:

```
===================================
  FASE 1: DESPLEGAR INFRAESTRUCTURA CON TERRAFORM
===================================

-> Inicializando Terraform...
-> Aplicando configuracion (esto tardara ~15-20 minutos)...
aws_vpc.main: Creating...
aws_ecr_repository.api: Creating...
...
OK Infraestructura desplegada
```

## 5.4 Al Finalizar

Al terminar, verás algo como:

```
===============================================================
                                                           
   OK DESPLIEGUE COMPLETADO EXITOSAMENTE                   
                                                           
===============================================================

URLS DE ACCESO:
   Frontend:  http://k8s-andespro-andesingr-abc123.us-east-1.elb.amazonaws.com/
   API:       http://k8s-andespro-andesingr-abc123.us-east-1.elb.amazonaws.com/api/products
   Health:    http://k8s-andespro-andesingr-abc123.us-east-1.elb.amazonaws.com/api/health
```

**🎉 ¡COPIA Y GUARDA ESTA URL!** La necesitarás para las pruebas.

---

# PASO 6: Probar la Aplicación

## 6.1 Acceder desde el Navegador

1. Copia la URL del **Frontend** que te dio el script
2. Ábrela en tu navegador (Chrome, Edge, etc.)
3. Deberías ver la página de **Andes Market**

## 6.2 Probar la API

### Ver Productos (GET)

Abre en el navegador:

```
http://TU_URL_ALB/api/products
```

Debe responder algo como:

```json
{
  "success": true,
  "products": []
}
```

### Crear Producto (POST)

En PowerShell:

```powershell
$URL = "http://TU_URL_ALB"  # Reemplaza con tu URL

$body = @{
    name = "Laptop HP"
    price = 2500
    stock = 10
} | ConvertTo-Json

Invoke-RestMethod -Uri "$URL/api/products" -Method POST -Body $body -ContentType "application/json"
```

Debe responder:

```json
{
  "success": true,
  "product": {
    "id": 1,
    "name": "Laptop HP",
    "price": 2500,
    "stock": 10
  }
}
```

### Listar Productos de Nuevo

```powershell
Invoke-RestMethod -Uri "$URL/api/products"
```

Ahora debe mostrar el producto que creaste.

## 6.3 Verificar Pods en Kubernetes

```powershell
kubectl get pods -n andes-prod
```

Debe mostrar algo como:

```
NAME                        READY   STATUS    RESTARTS   AGE
api-5d6f9c8b7d-abcde        1/1     Running   0          5m
api-5d6f9c8b7d-fghij        1/1     Running   0          5m
frontend-7b8c9d6e5f-klmno   1/1     Running   0          5m
frontend-7b8c9d6e5f-pqrst   1/1     Running   0          5m
postgres-0                  1/1     Running   0          8m
```

---

# PASO 7: Prueba de Carga y HPA

## 7.1 Verificar HPA Inicial

```powershell
kubectl get hpa -n andes-prod
```

Debe mostrar:

```
NAME      REFERENCE        TARGETS   MINPODS   MAXPODS   REPLICAS   AGE
api-hpa   Deployment/api   15%/60%   2         6         2          5m
```

**Inicialmente debe tener 2 réplicas.**

## 7.2 Instalar k6 (Herramienta de Carga)

### Opción A: Con Chocolatey

```powershell
choco install k6 -y
```

### Opción B: Descargar oficial

1. Ve a: https://github.com/grafana/k6/releases
2. Descarga **k6-v0.x.x-windows-amd64.zip**
3. Descomprime y mueve `k6.exe` a `C:\Program Files\`

**Verificar:**

```powershell
k6 version
```

## 7.3 Ejecutar Prueba de Carga

```powershell
cd load-test

# Configurar URL de tu aplicación
$env:API_URL = "http://TU_URL_ALB"  # REEMPLAZA CON TU URL

# Ejecutar prueba de carga (5 minutos)
k6 run k6-load-test.js
```

### ¿Qué hace la prueba?

- Simula **100 usuarios virtuales** simultáneos
- Durante **5 minutos**
- Haciendo peticiones a `/api/products`

## 7.4 Monitorear HPA en Tiempo Real

**Abre OTRA ventana de PowerShell** (sin cerrar la prueba de carga):

```powershell
kubectl get hpa api-hpa -n andes-prod -w
```

La opción `-w` (watch) actualiza en tiempo real.

Verás algo como:

```
NAME      REFERENCE        TARGETS    MINPODS   MAXPODS   REPLICAS
api-hpa   Deployment/api   15%/60%    2         6         2
api-hpa   Deployment/api   85%/60%    2         6         2        <- CPU sube
api-hpa   Deployment/api   85%/60%    2         6         4        <- Escala a 4
api-hpa   Deployment/api   72%/60%    2         6         4
api-hpa   Deployment/api   73%/60%    2         6         6        <- Escala a 6 (máx)
```

**Después de terminar la prueba:**

```
api-hpa   Deployment/api   10%/60%    2         6         6
api-hpa   Deployment/api   10%/60%    2         6         2        <- Vuelve a 2 (~5 min)
```

## 7.5 Ver Pods Escalando

En otra terminal:

```powershell
kubectl get pods -n andes-prod -w
```

Verás nuevos pods creándose:

```
NAME                   READY   STATUS              RESTARTS   AGE
api-5d6f9c8b7d-abcde   1/1     Running             0          10m
api-5d6f9c8b7d-fghij   1/1     Running             0          10m
api-5d6f9c8b7d-uvwxy   0/1     ContainerCreating   0          5s   <- Nuevo
api-5d6f9c8b7d-12345   0/1     Pending             0          2s   <- Nuevo
```

---

# PASO 8: Capturar Evidencias

Captura estas pantallas para tu informe:

## 8.1 AWS Console

### VPC
1. Ve a: https://console.aws.amazon.com/vpc
2. Click en **Your VPCs**
3. Captura la VPC `andes-eks-concaflores-vpc`

### EKS Cluster
1. Ve a: https://console.aws.amazon.com/eks
2. Captura el cluster `andes-eks-concaflores`
3. Click en el cluster > pestaña **Compute**
4. Captura los node groups

### ECR
1. Ve a: https://console.aws.amazon.com/ecr
2. Captura los repositorios:
   - `andes-eks-concaflores-api`
   - `andes-eks-concaflores-frontend`

## 8.2 Comandos PowerShell

Ejecuta y captura la salida de:

```powershell
# Nodos
kubectl get nodes -o wide

# Pods
kubectl get pods -n andes-prod

# Todos los recursos
kubectl get all -n andes-prod

# HPA
kubectl get hpa -n andes-prod

# Ingress
kubectl get ingress -n andes-prod

# Métricas
kubectl top nodes
kubectl top pods -n andes-prod
```

## 8.3 Aplicación Funcionando

1. Captura la URL del frontend en el navegador
2. Captura la respuesta de `/api/products` con productos
3. Captura el resultado de k6 (resumen final)
4. Captura el HPA escalando durante la prueba

---

# PASO 9: Destruir Todo

**⚠️ MUY IMPORTANTE: HAZ ESTO AL TERMINAR**

Si no destruyes todo, te seguirán cobrando ~$5 USD por día.

## 9.1 Ejecutar Script de Destrucción

```powershell
cd C:\Users\MATHEW\Desktop\EKS\andes-eks-ConcaFlores
.\scripts\destroy-auto.ps1
```

El script hace:

1. Elimina todos los recursos de Kubernetes (Ingress, pods, services)
2. Espera a que el ALB se elimine completamente (~5 min)
3. Ejecuta `terraform destroy` para eliminar VPC, EKS, ECR
4. Verifica que no queden recursos huérfanos

**Tiempo: ~15 minutos**

## 9.2 Verificar en AWS Console

Verifica manualmente que TODO se eliminó:

### Load Balancers
1. Ve a: https://console.aws.amazon.com/ec2/v2/home?region=us-east-1#LoadBalancers
2. **Debe estar VACÍO**

### NAT Gateways
1. Ve a: https://console.aws.amazon.com/vpc/home?region=us-east-1#NatGateways
2. **Debe estar VACÍO** (o en estado "deleted")

### EBS Volumes
1. Ve a: https://console.aws.amazon.com/ec2/v2/home?region=us-east-1#Volumes
2. **No debe haber volúmenes** del proyecto

### EKS Clusters
1. Ve a: https://console.aws.amazon.com/eks/home?region=us-east-1#/clusters
2. **Debe estar VACÍO**

### VPC
1. Ve a: https://console.aws.amazon.com/vpc/home?region=us-east-1#vpcs
2. Solo debe quedar la VPC **default** (172.31.0.0/16)

## 9.3 Verificar Facturación

1. Ve a: https://console.aws.amazon.com/billing/home
2. Click en **Bills** (Facturas)
3. Verifica los cargos del mes actual
4. Debe ser ~$5 USD o menos (1 día de uso)

---

# TROUBLESHOOTING

## Problema 1: Terraform falla con "InvalidParameterException: Following required service principals are disabled"

**Causa:** AWS Org restrictions en cuenta nueva

**Solución:**

```powershell
# Habilitar EKS Pod Identity
aws eks enable-pod-identity-association --cluster-name andes-eks-concaflores --region us-east-1
```

Luego vuelve a ejecutar `terraform apply`.

---

## Problema 2: "Error creating IAM Role: EntityAlreadyExists"

**Causa:** Rol ya existe de un intento anterior

**Solución:**

```powershell
cd infra
terraform destroy -auto-approve
# Espera 5 minutos
terraform apply -auto-approve
```

---

## Problema 3: ALB no se crea (Ingress sin ADDRESS)

**Causa:** AWS Load Balancer Controller no está funcionando

**Verificar:**

```powershell
kubectl get pods -n kube-system | Select-String "aws-load-balancer"
```

Debe mostrar 2 pods en estado `Running`.

**Solución:**

```powershell
# Ver logs del controller
kubectl logs -n kube-system deployment/aws-load-balancer-controller
```

Si no existe, reinstálalo manualmente:

```powershell
helm repo add eks https://aws.github.io/eks-charts
helm repo update

# Obtener el ARN del rol
cd infra
$LB_ROLE_ARN = terraform output -raw aws_load_balancer_controller_role_arn

# Instalar
helm install aws-load-balancer-controller eks/aws-load-balancer-controller `
  -n kube-system `
  --set clusterName=andes-eks-concaflores `
  --set serviceAccount.create=true `
  --set serviceAccount.name=aws-load-balancer-controller `
  --set "serviceAccount.annotations.eks\.amazonaws\.com/role-arn=$LB_ROLE_ARN"
```

---

## Problema 4: HPA no escala

**Causa:** metrics-server no está funcionando

**Verificar:**

```powershell
kubectl top nodes
```

Si da error, reinstala metrics-server:

```powershell
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

Espera 1 minuto y verifica:

```powershell
kubectl get deployment metrics-server -n kube-system
```

---

## Problema 5: Docker falla al construir imágenes

**Causa:** Docker Desktop no está corriendo

**Solución:**

1. Abre **Docker Desktop** desde el menú inicio
2. Espera a que diga "Engine running"
3. Vuelve a ejecutar el script

---

## Problema 6: "AccessDenied" al crear recursos

**Causa:** Credenciales mal configuradas o sin permisos

**Verificar:**

```powershell
aws sts get-caller-identity
```

Debe mostrar tu usuario IAM con `AdministratorAccess`.

**Solución:**

```powershell
aws configure
# Vuelve a ingresar Access Key y Secret Key
```

---

## Problema 7: "terraform destroy" falla

**Causa:** Recursos de Kubernetes (ALB, EBS) no se eliminaron primero

**Solución manual:**

```powershell
# 1. Eliminar Ingress
kubectl delete ingress andes-ingress -n andes-prod

# 2. Eliminar todo el namespace
kubectl delete namespace andes-prod

# 3. Esperar 5 minutos
Start-Sleep -Seconds 300

# 4. Verificar que el ALB se eliminó en AWS Console
# 5. Ejecutar terraform destroy
cd infra
terraform destroy -auto-approve
```

---

## Problema 8: Se acabaron los créditos AWS

**Síntoma:** Recursos no se crean o se detienen

**Verificar:**

1. Ve a: https://console.aws.amazon.com/billing/home
2. Click en **Credits**
3. Verifica el saldo

**Solución:** Si se acabaron, necesitas agregar método de pago o pedir más créditos educativos.

---

# RESUMEN DE COMANDOS CLAVE

```powershell
# Configurar AWS
aws configure

# Verificar identidad
aws sts get-caller-identity

# Desplegar TODO
cd C:\Users\MATHEW\Desktop\EKS\andes-eks-ConcaFlores
.\scripts\deploy-auto.ps1

# Ver pods
kubectl get pods -n andes-prod

# Ver HPA
kubectl get hpa -n andes-prod

# Logs de API
kubectl logs -f deployment/api -n andes-prod

# Destruir TODO
.\scripts\destroy-auto.ps1
```

---

# CHECKLIST FINAL

Antes de entregar, verifica que tengas:

- [ ] Repositorio en GitHub con todo el código
- [ ] Informe PDF con evidencias de las 9 fases
- [ ] Video de 5-8 minutos mostrando:
  - Aplicación funcionando (Frontend + API)
  - Crear y listar productos
  - Prueba de carga y HPA escalando
  - Pipeline de GitHub Actions (si lo hiciste)
- [ ] README.md con instrucciones de despliegue
- [ ] TODO destruido en AWS (factura ~$5 USD o menos)

---

# CONTACTO

**Profesor:** jean.simon@vallegrande.edu.pe  
**Asunto:** S09 AP7 – Pierre Alexis Conca Flores  
**Adjuntar:** Enlace al repositorio GitHub

---

**¡ÉXITO EN TU PRÁCTICA! 🚀**
