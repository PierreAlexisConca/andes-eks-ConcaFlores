# 📸 Lista Completa de Capturas para el Informe

Este documento lista **EXACTAMENTE** qué capturas necesitas para el informe PDF.

---

## 📂 Preparación

```powershell
# Crear carpeta para capturas
New-Item -ItemType Directory -Path docs/capturas -Force

# Levantar servicios
docker compose up -d

# Verificar que todo funcione
docker compose ps
start http://localhost
```

---

## 🎯 Capturas por Fase

### FASE 1: Red Base con IaC

**Captura 1: vpc.tf - Código completo**
```powershell
code infra/vpc.tf
```
- Tomar screenshot del archivo completo en VS Code
- Debe verse: VPC, subredes públicas/privadas, NAT Gateway
- Resaltar: etiquetas `kubernetes.io/role/elb`
- **Guardar como**: `docs/capturas/fase1-vpc-code.png`

**Captura 2: Terraform Plan Output**
```powershell
cd infra
terraform plan > plan-output.txt
code plan-output.txt
```
- Screenshot mostrando recursos a crear (VPC, subnets, NAT, etc.)
- **Guardar como**: `docs/capturas/fase1-terraform-plan.png`

**Captura 3: Variables de VPC**
```powershell
code infra/variables.tf
```
- Screenshot mostrando variable `vpc_cidr = "10.0.0.0/16"`
- **Guardar como**: `docs/capturas/fase1-variables.png`

---

### FASE 2: Clúster EKS

**Captura 4: eks.tf - Configuración del cluster**
```powershell
code infra/eks.tf
```
- Screenshot del recurso `aws_eks_cluster`
- Resaltar: versión 1.31, OIDC provider
- **Guardar como**: `docs/capturas/fase2-eks-cluster-code.png`

**Captura 5: eks.tf - Node Group**
```powershell
# Scroll down en eks.tf
```
- Screenshot del `aws_eks_node_group`
- Resaltar: instance_types = ["t3.small"], min=1, max=3
- **Guardar como**: `docs/capturas/fase2-node-group-code.png`

**Captura 6: main.tf - Providers**
```powershell
code infra/main.tf
```
- Screenshot mostrando provider AWS y versiones
- **Guardar como**: `docs/capturas/fase2-providers.png`

---

### FASE 3: Complementos del Clúster

**Captura 7: IAM Policy AWS LB Controller**
```powershell
code infra/iam-policy-aws-lb-controller.json
```
- Screenshot del archivo JSON
- Resaltar algunos permisos importantes
- **Guardar como**: `docs/capturas/fase3-lb-controller-policy.png`

**Captura 8: Addons en eks.tf**
```powershell
code infra/eks.tf
# Buscar: cluster_addons
```
- Screenshot mostrando CoreDNS, kube-proxy, VPC CNI
- **Guardar como**: `docs/capturas/fase3-eks-addons.png`

**Captura 9: Script de setup**
```powershell
code scripts/setup-cluster.sh
```
- Screenshot mostrando instalación de metrics-server, aws-lb-controller
- **Guardar como**: `docs/capturas/fase3-setup-script.png`

---

### FASE 4: Imágenes en ECR

**Captura 10: ecr.tf - Repositorios**
```powershell
code infra/ecr.tf
```
- Screenshot mostrando repositorios con `scan_on_push = true`
- **Guardar como**: `docs/capturas/fase4-ecr-code.png`

**Captura 11: Dockerfile API - Multi-stage**
```powershell
code apps/api/Dockerfile
```
- Screenshot completo del Dockerfile
- Resaltar: FROM node:18-alpine, USER node
- **Guardar como**: `docs/capturas/fase4-api-dockerfile.png`

**Captura 12: Dockerfile Frontend**
```powershell
code apps/frontend/Dockerfile
```
- Screenshot del Dockerfile
- Resaltar: multi-stage build, nginx
- **Guardar como**: `docs/capturas/fase4-frontend-dockerfile.png`

**Captura 13: Pipeline - Build y Push**
```powershell
code .github/workflows/deploy.yaml
# Buscar sección: Build and push
```
- Screenshot del step de build y push a ECR
- **Guardar como**: `docs/capturas/fase4-pipeline-build.png`

---

### FASE 5: Despliegue de la Aplicación

**Captura 14: namespace.yaml**
```powershell
code k8s/namespace.yaml
```
- Screenshot del manifest
- **Guardar como**: `docs/capturas/fase5-namespace.png`

**Captura 15: db-statefulset.yaml - Completo**
```powershell
code k8s/db-statefulset.yaml
```
- Screenshot mostrando StatefulSet de PostgreSQL
- Resaltar: volumeClaimTemplates, storage: 5Gi
- **Guardar como**: `docs/capturas/fase5-db-statefulset.png`

**Captura 16: db-storageclass.yaml**
```powershell
code k8s/db-storageclass.yaml
```
- Screenshot mostrando StorageClass gp3
- Resaltar: reclaimPolicy: Retain
- **Guardar como**: `docs/capturas/fase5-storageclass.png`

**Captura 17: api-deployment.yaml - Deployment**
```powershell
code k8s/api-deployment.yaml
```
- Screenshot mostrando replicas: 2, resources, probes
- **Guardar como**: `docs/capturas/fase5-api-deployment.png`

**Captura 18: api-configmap.yaml**
```powershell
code k8s/api-configmap.yaml
```
- Screenshot del ConfigMap
- **Guardar como**: `docs/capturas/fase5-api-configmap.png`

**Captura 19: frontend-deployment.yaml**
```powershell
code k8s/frontend-deployment.yaml
```
- Screenshot del Deployment del frontend
- **Guardar como**: `docs/capturas/fase5-frontend-deployment.png`

**Captura 20: Docker Compose PS**
```powershell
docker compose ps
```
- Screenshot mostrando 3 servicios UP
- **Guardar como**: `docs/capturas/fase5-services-running.png`

**Captura 21: Aplicación Web Funcionando**
```
Abrir navegador: http://localhost
```
- Screenshot de la interfaz "Andes Market"
- Debe verse el título y la lista de productos
- **Guardar como**: `docs/capturas/fase5-app-web.png`

**Captura 22: Crear Producto**
```
En el navegador, llenar formulario y crear producto
```
- Screenshot del formulario lleno antes de enviar
- **Guardar como**: `docs/capturas/fase5-crear-producto.png`

**Captura 23: Lista de Productos**
```
Después de crear varios productos
```
- Screenshot mostrando 5+ productos en la lista
- **Guardar como**: `docs/capturas/fase5-lista-productos.png`

**Captura 24: Verificar BD**
```powershell
docker exec andes-postgres psql -U andesadmin -d andesmarket -c "SELECT * FROM products;"
```
- Screenshot del output mostrando datos en la tabla
- **Guardar como**: `docs/capturas/fase5-db-data.png`

---

### FASE 6: Exposición con Ingress (ALB)

**Captura 25: ingress.yaml**
```powershell
code k8s/ingress.yaml
```
- Screenshot completo
- Resaltar: anotaciones alb.ingress.kubernetes.io
- **Guardar como**: `docs/capturas/fase6-ingress-code.png`

**Captura 26: API JSON Response**
```
Abrir navegador: http://localhost:3000/api/products
```
- Screenshot del JSON devuelto por la API
- **Guardar como**: `docs/capturas/fase6-api-json.png`

**Captura 27: Health Check**
```
Abrir navegador: http://localhost:3000/api/health
```
- Screenshot mostrando `{"status":"healthy"}`
- **Guardar como**: `docs/capturas/fase6-health-check.png`

---

### FASE 7: Escalado Automático

**Captura 28: api-hpa.yaml**
```powershell
code k8s/api-hpa.yaml
```
- Screenshot del HPA
- Resaltar: minReplicas: 2, maxReplicas: 6, targetCPU: 60%
- **Guardar como**: `docs/capturas/fase7-hpa-code.png`

**Captura 29: Script k6 Load Test**
```powershell
code load-test/k6-load-test.js
```
- Screenshot del script de prueba de carga
- **Guardar como**: `docs/capturas/fase7-k6-script.png`

**Captura 30: Ejecutar Load Test**
```powershell
cd load-test
.\run-load-test.ps1
```
- Screenshot del output de k6 mostrando:
  - Virtual users: 50
  - Duration: 2m
  - Requests total
  - Response times
- **Guardar como**: `docs/capturas/fase7-k6-output.png`

**Captura 31: Docker Stats Durante Carga**
```powershell
# En otra terminal mientras corre k6
docker stats --no-stream andes-api
```
- Screenshot mostrando uso de CPU y memoria
- **Guardar como**: `docs/capturas/fase7-docker-stats.png`

---

### FASE 8: Actualización Sin Cortes y Rollback

**Captura 32: Deployment Strategy**
```powershell
code k8s/api-deployment.yaml
# Buscar: strategy
```
- Screenshot mostrando:
```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxUnavailable: 0
    maxSurge: 1
```
- **Guardar como**: `docs/capturas/fase8-rolling-update-strategy.png`

**Captura 33: Modificar Versión**
```powershell
code apps/api/server.js
# Agregar endpoint /api/version
```
- Screenshot del código agregado:
```javascript
app.get('/api/version', (req, res) => {
  res.json({ version: '1.1.0', timestamp: new Date() });
});
```
- **Guardar como**: `docs/capturas/fase8-version-update.png`

**Captura 34: Health Check Durante Update**
```powershell
# Terminal 1: Loop de requests
while ($true) { 
  try {
    $response = Invoke-RestMethod http://localhost:3000/api/health
    Write-Host "✅ OK - $($response.status)" -ForegroundColor Green
  } catch {
    Write-Host "❌ ERROR" -ForegroundColor Red
  }
  Start-Sleep -Seconds 1
}

# Terminal 2: Actualizar servicio
docker compose up -d --build api
```
- Screenshot mostrando que NO hubo errores durante el update
- **Guardar como**: `docs/capturas/fase8-zero-downtime.png`

**Captura 35: Nueva Versión Funcionando**
```
Navegador: http://localhost:3000/api/version
```
- Screenshot mostrando `{"version":"1.1.0"}`
- **Guardar como**: `docs/capturas/fase8-new-version.png`

**Captura 36: Logs de Actualización**
```powershell
docker compose logs api --tail 30
```
- Screenshot mostrando logs del proceso
- **Guardar como**: `docs/capturas/fase8-update-logs.png`

---

### FASE 9: CI/CD, Observabilidad y Limpieza

**Captura 37: Pipeline Completo**
```powershell
code .github/workflows/deploy.yaml
```
- Screenshot del workflow completo
- **Guardar como**: `docs/capturas/fase9-pipeline-full.png`

**Captura 38: Pipeline - AWS Credentials**
```powershell
# En deploy.yaml, buscar: Configure AWS credentials
```
- Screenshot mostrando uso de OIDC (role-to-assume)
- **Guardar como**: `docs/capturas/fase9-pipeline-oidc.png`

**Captura 39: Logs de Aplicación**
```powershell
docker compose logs api --tail 50
```
- Screenshot de logs mostrando requests HTTP
- **Guardar como**: `docs/capturas/fase9-app-logs.png`

**Captura 40: Script de Destroy**
```powershell
code scripts/destroy.sh
```
- Screenshot del script de limpieza
- **Guardar como**: `docs/capturas/fase9-destroy-script.png`

**Captura 41: Terraform Destroy Plan**
```powershell
cd infra
terraform plan -destroy > destroy-plan.txt
code destroy-plan.txt
```
- Screenshot mostrando recursos que se eliminarían
- **Guardar como**: `docs/capturas/fase9-destroy-plan.png`

---

## 🎨 Capturas Extra (Opcionales pero Recomendadas)

**Captura 42: Estructura del Proyecto**
```powershell
tree /F /A > tree-output.txt
code tree-output.txt
```
- Screenshot de la estructura de carpetas
- **Guardar como**: `docs/capturas/extra-project-structure.png`

**Captura 43: docker-compose.yml**
```powershell
code docker-compose.yml
```
- Screenshot completo del archivo
- **Guardar como**: `docs/capturas/extra-docker-compose.png`

**Captura 44: Variables de Entorno**
```powershell
code k8s/api-configmap.yaml
code k8s/db-secret.yaml
```
- Screenshot lado a lado de ConfigMap y Secret
- **Guardar como**: `docs/capturas/extra-config-secret.png`

**Captura 45: Tabla de Equivalencia**
Crear una tabla en Word/PowerPoint mostrando:
```
Docker Compose          →  Kubernetes EKS
─────────────────────────────────────────
postgres service        →  StatefulSet + PVC
api service             →  Deployment + HPA
frontend service        →  Deployment
ports 80:8080           →  ALB + Ingress
volumes                 →  PersistentVolume
```
- Screenshot de la tabla
- **Guardar como**: `docs/capturas/extra-equivalencia.png`

---

## 📐 Diagrama de Arquitectura

**Captura 46: Diagrama AWS EKS**

Crear en draw.io, Lucidchart o Excalidraw:

**Componentes a incluir**:
```
Internet
    ↓
Application Load Balancer (en subnets públicas)
    ↓
├─ Ingress Controller
│
VPC (10.0.0.0/16)
├─ Subnet Pública 1 (us-east-1a)
│  └─ NAT Gateway
├─ Subnet Pública 2 (us-east-1b)
│  └─ NAT Gateway (opcional)
│
├─ Subnet Privada 1 (us-east-1a)
│  ├─ EKS Worker Node 1 (t3.small)
│  │  ├─ Pod: Frontend (Nginx)
│  │  ├─ Pod: API (Node.js)
│  │  └─ Pod: PostgreSQL
│  │
├─ Subnet Privada 2 (us-east-1b)
│  ├─ EKS Worker Node 2 (t3.small)
│  │  ├─ Pod: Frontend (Nginx)
│  │  └─ Pod: API (Node.js)
│
EKS Control Plane (AWS Managed)
│
ECR
├─ Repository: andes-api
└─ Repository: andes-frontend
│
EBS Volumes
└─ Volume 5Gi (PostgreSQL data)
```

**Colores sugeridos**:
- 🔵 Azul: Componentes AWS (VPC, EKS, ALB, ECR)
- 🟢 Verde: Pods de aplicación (Frontend, API)
- 🟡 Amarillo: Base de datos (PostgreSQL)
- 🟠 Naranja: Storage (EBS)

**Herramientas**:
- draw.io: https://app.diagrams.net/
- Lucidchart: https://www.lucidchart.com/
- Excalidraw: https://excalidraw.com/

- **Guardar como**: `docs/capturas/diagrama-arquitectura.png`

---

## ✅ Checklist de Capturas

Usa esto para verificar que tienes todo:

### Fase 1 - Red Base (3 capturas)
- [ ] `fase1-vpc-code.png`
- [ ] `fase1-terraform-plan.png`
- [ ] `fase1-variables.png`

### Fase 2 - Clúster EKS (3 capturas)
- [ ] `fase2-eks-cluster-code.png`
- [ ] `fase2-node-group-code.png`
- [ ] `fase2-providers.png`

### Fase 3 - Complementos (3 capturas)
- [ ] `fase3-lb-controller-policy.png`
- [ ] `fase3-eks-addons.png`
- [ ] `fase3-setup-script.png`

### Fase 4 - ECR (4 capturas)
- [ ] `fase4-ecr-code.png`
- [ ] `fase4-api-dockerfile.png`
- [ ] `fase4-frontend-dockerfile.png`
- [ ] `fase4-pipeline-build.png`

### Fase 5 - Despliegue (11 capturas)
- [ ] `fase5-namespace.png`
- [ ] `fase5-db-statefulset.png`
- [ ] `fase5-storageclass.png`
- [ ] `fase5-api-deployment.png`
- [ ] `fase5-api-configmap.png`
- [ ] `fase5-frontend-deployment.png`
- [ ] `fase5-services-running.png`
- [ ] `fase5-app-web.png`
- [ ] `fase5-crear-producto.png`
- [ ] `fase5-lista-productos.png`
- [ ] `fase5-db-data.png`

### Fase 6 - Ingress (3 capturas)
- [ ] `fase6-ingress-code.png`
- [ ] `fase6-api-json.png`
- [ ] `fase6-health-check.png`

### Fase 7 - HPA (4 capturas)
- [ ] `fase7-hpa-code.png`
- [ ] `fase7-k6-script.png`
- [ ] `fase7-k6-output.png`
- [ ] `fase7-docker-stats.png`

### Fase 8 - Updates (5 capturas)
- [ ] `fase8-rolling-update-strategy.png`
- [ ] `fase8-version-update.png`
- [ ] `fase8-zero-downtime.png`
- [ ] `fase8-new-version.png`
- [ ] `fase8-update-logs.png`

### Fase 9 - CI/CD (5 capturas)
- [ ] `fase9-pipeline-full.png`
- [ ] `fase9-pipeline-oidc.png`
- [ ] `fase9-app-logs.png`
- [ ] `fase9-destroy-script.png`
- [ ] `fase9-destroy-plan.png`

### Extras (5 capturas)
- [ ] `extra-project-structure.png`
- [ ] `extra-docker-compose.png`
- [ ] `extra-config-secret.png`
- [ ] `extra-equivalencia.png`
- [ ] `diagrama-arquitectura.png`

**Total**: 46 capturas

**Recomendación**: Mínimo usa 25-30 de las más importantes para tu PDF de 12 páginas.

---

## 💡 Tips para Capturas Profesionales

### 1. Calidad de Imagen
- **Resolución**: Mínimo 1920x1080
- **Formato**: PNG (mejor calidad que JPG para código)
- **Herramienta**: Windows + Shift + S (Snipping Tool)

### 2. Código en VS Code
- **Tema**: Dark+ (oscuro) o Light+ (claro) - consistente
- **Zoom**: Ctrl + "+" para agrandar fuente si es necesario
- **Ocultar**: Sidebar y terminal si ocupan mucho espacio
- **Resaltar**: Líneas importantes con un rectángulo en Paint

### 3. Terminal PowerShell
- **Limpiar**: `cls` antes de cada comando
- **Colores**: PowerShell tiene colores por defecto
- **Ancho**: Ajustar ventana para que no se corten líneas
- **Prompt**: Debe verse limpio

### 4. Navegador
- **F11**: Pantalla completa para más espacio
- **Zoom**: 100% (no acercado ni alejado)
- **DevTools**: Cerrar si no es relevante
- **Extensiones**: Ocultar barra de extensiones

### 5. Anotaciones
Después de capturar, puedes agregar:
- Flechas señalando partes importantes
- Recuadros rojos alrededor de código clave
- Texto: "Este es el HPA"
- Usar Paint, PowerPoint o herramientas online

---

## 📏 Formato para el PDF

Al insertar en Word/Google Docs:

1. **Tamaño**: Ajustar a ~15cm de ancho (legible)
2. **Pie de foto**: Siempre agregar
   ```
   Figura 5.1: Deployment de la API con 2 réplicas y probes configuradas
   ```
3. **Ubicación**: Después del párrafo que la menciona
4. **Calidad**: No comprimir demasiado (mantener texto legible)

---

¡Con estas capturas tendrás un informe completo y profesional! 📸✨
