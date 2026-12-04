# Andes Market - EKS Infrastructure

Práctica calificada S09 | AP7: Despliegue de Infraestructura K8s en AWS

**Alumno**: ConcaFlores  
**Curso**: Kubernetes y DevOps  
**Proyecto**: Andes Market - Migración a Amazon EKS

## 📋 Descripción

Este proyecto despliega una aplicación de 3 capas (frontend, API, base de datos) en Amazon EKS con infraestructura como código (Terraform), incluyendo escalado automático, CI/CD con GitHub Actions, y monitoreo.

## 🏗️ Arquitectura

```
Internet
    ↓
Application Load Balancer (ALB)
    ↓
┌─────────────────────────────────────────┐
│  EKS Cluster (andes-eks-concaflores)    │
│  Namespace: andes-prod                   │
│                                          │
│  ┌──────────┐  ┌──────────┐  ┌────────┐│
│  │ Frontend │  │   API    │  │   DB   ││
│  │  Nginx   │→ │ Node.js  │→ │Postgres││
│  │ 2 pods   │  │ 2-6 pods │  │1 pod   ││
│  └──────────┘  └──────────┘  └────────┘│
│       ↑              ↑           ↑      │
│       │              │           │      │
│   Service       Service +    StatefulSet│
│   ClusterIP     ClusterIP   + PVC (5Gi)│
│                     +                    │
│                    HPA                   │
└─────────────────────────────────────────┘
```

**Componentes AWS**:
- VPC: 10.0.0.0/16, 2 AZs (us-east-1a, us-east-1b)
- Subredes: 2 públicas, 2 privadas
- NAT Gateway: 1 (compartido para ahorrar costos)
- EKS Cluster: Kubernetes 1.31
- Node Group: 2 nodos t3.small (1 mín, 3 máx)
- ECR: 2 repositorios (frontend, api)
- ALB: Gestionado por AWS Load Balancer Controller

## 📁 Estructura del Proyecto

```
andes-eks-concaflores/
├── infra/                      # Terraform IaC
│   ├── main.tf                 # Provider y configuración
│   ├── variables.tf            # Variables
│   ├── vpc.tf                  # VPC, subredes, NAT Gateway
│   ├── eks.tf                  # EKS cluster, node groups, OIDC
│   ├── ecr.tf                  # Repositorios ECR
│   ├── outputs.tf              # Outputs
│   └── iam-policy-aws-lb-controller.json
│
├── apps/
│   ├── frontend/               # Aplicación Frontend
│   │   ├── index.html          # UI con HTML/CSS/JS
│   │   ├── nginx.conf          # Configuración Nginx
│   │   └── Dockerfile          # Multi-stage, non-root
│   │
│   └── api/                    # API REST
│       ├── server.js           # Node.js + Express + PostgreSQL
│       ├── package.json
│       └── Dockerfile          # Multi-stage, non-root
│
├── k8s/                        # Manifiestos Kubernetes
│   ├── namespace.yaml
│   ├── db-secret.yaml
│   ├── db-storageclass.yaml
│   ├── db-statefulset.yaml    # PostgreSQL con PVC
│   ├── api-configmap.yaml
│   ├── api-deployment.yaml    # API con 2 réplicas
│   ├── api-hpa.yaml           # HPA: 2-6 pods, 60% CPU
│   ├── frontend-deployment.yaml # Frontend con 2 réplicas
│   └── ingress.yaml           # ALB Ingress
│
├── .github/workflows/
│   └── deploy.yaml            # CI/CD con GitHub Actions
│
├── load-test/                 # Pruebas de carga
│   ├── k6-load-test.js       # Script k6
│   ├── run-load-test.sh      # Script bash
│   ├── run-load-test.ps1     # Script PowerShell
│   └── README.md
│
├── scripts/
│   ├── setup-cluster.sh      # Script de configuración inicial
│   └── destroy.sh            # Script de limpieza completa
│
├── docs/                     # Documentación e informe
│   └── (informe PDF aquí)
│
└── README.md                 # Este archivo
```

## ⚠️ IMPORTANTE: Local vs AWS

### Para PRACTICAR: Usa Minikube (Local - GRATIS)
👉 **Ver [LOCAL-TESTING.md](LOCAL-TESTING.md)** para practicar sin gastar dinero.

### Para ENTREGAR: Usa AWS EKS (Nube - REQUIERE CRÉDITOS)
👉 **Sigue las instrucciones de abajo** para el despliegue real en AWS.

**Estrategia recomendada:**
1. 📚 Practica 1-2 semanas en local (gratis)
2. 🚀 Despliega en AWS solo cuando estés listo (1 día)
3. 📸 Toma capturas y graba video
4. 🧹 **DESTRUYE TODO inmediatamente** para evitar cargos

---

## 🚀 Despliegue en AWS EKS

### Requisitos Previos

- AWS CLI v2 configurado
- Terraform >= 1.6
- kubectl (compatible con K8s 1.31)
- Helm 3
- Docker
- Git

**Verificar instalaciones**:
```bash
aws --version
terraform --version
kubectl version --client
helm version
docker --version
```

### Paso 1: Configurar AWS

```bash
# Configurar credenciales AWS
aws configure

# Verificar identidad
aws sts get-caller-identity
```

### Paso 2: Desplegar Infraestructura

```bash
# Navegar a la carpeta de infraestructura
cd infra

# Inicializar Terraform
terraform init

# Revisar el plan
terraform plan

# Aplicar (tarda ~15-20 minutos)
terraform apply

# Guardar outputs
terraform output > outputs.txt
```

**Outputs importantes**:
- `cluster_name`: Nombre del clúster EKS
- `ecr_api_repository_url`: URL del repositorio ECR para API
- `ecr_frontend_repository_url`: URL del repositorio ECR para Frontend
- `aws_load_balancer_controller_role_arn`: ARN del rol IAM

### Paso 3: Configurar kubectl

```bash
# Actualizar kubeconfig
aws eks update-kubeconfig --name andes-eks-concaflores --region us-east-1

# Verificar conexión
kubectl get nodes
```

### Paso 4: Instalar Complementos del Clúster

```bash
cd ../scripts
chmod +x setup-cluster.sh
./setup-cluster.sh
```

Este script instala:
- metrics-server
- AWS Load Balancer Controller
- EBS CSI Driver
- Despliega la base de datos

### Paso 5: Construir y Publicar Imágenes

```bash
# Obtener URL de ECR
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
AWS_REGION="us-east-1"

# Login a ECR
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Construir y publicar API
cd ../apps/api
docker build -t $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-api:v1.0.0 .
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-api:v1.0.0

# Construir y publicar Frontend
cd ../frontend
docker build -t $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-frontend:v1.0.0 .
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-frontend:v1.0.0
```

### Paso 6: Actualizar Manifiestos con URLs de ECR

Editar los siguientes archivos y reemplazar `ACCOUNT_ID` con tu ID de cuenta AWS:
- `k8s/api-deployment.yaml`
- `k8s/frontend-deployment.yaml`

### Paso 7: Desplegar Aplicación

```bash
cd ../../k8s

# Aplicar manifiestos
kubectl apply -f api-deployment.yaml
kubectl apply -f frontend-deployment.yaml
kubectl apply -f api-hpa.yaml
kubectl apply -f ingress.yaml

# Verificar despliegue
kubectl get all -n andes-prod
```

### Paso 8: Obtener URL de Acceso

```bash
# Obtener URL del ALB (tarda 2-3 minutos)
kubectl get ingress andes-ingress -n andes-prod

# O con jsonpath
kubectl get ingress andes-ingress -n andes-prod -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

Acceder a:
- Frontend: `http://<ALB-URL>/`
- API: `http://<ALB-URL>/api/products`
- Health: `http://<ALB-URL>/api/health`

## 🧪 Pruebas

### Prueba de Carga y HPA

```bash
cd ../load-test

# En Windows
.\run-load-test.ps1

# En Linux/macOS
./run-load-test.sh
```

**Monitorear HPA**:
```bash
# En otra terminal
kubectl get hpa api-hpa -n andes-prod -w
```

Deberías ver:
- Inicio: 2 réplicas
- Durante carga: Escalar hasta 6 réplicas
- Después: Volver a 2 réplicas (~5 min)

### Actualización Sin Cortes

```bash
# Desplegar v1.1.0 de la API
cd ../apps/api

# Modificar server.js (cambiar VERSION a "1.1.0")
# Reconstruir y publicar
docker build -t $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-api:v1.1.0 .
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-api:v1.1.0

# Actualizar deployment
kubectl set image deployment/api api=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/andes-eks-concaflores-api:v1.1.0 -n andes-prod
kubectl set env deployment/api APP_VERSION=1.1.0 -n andes-prod

# Monitorear rollout
kubectl rollout status deployment/api -n andes-prod

# Mientras tanto, en otra terminal, hacer peticiones continuas
while true; do curl http://<ALB-URL>/api/health; sleep 1; done
```

No deberías ver errores durante el rollout.

### Rollback

```bash
# Ver historial
kubectl rollout history deployment/api -n andes-prod

# Rollback a versión anterior
kubectl rollout undo deployment/api -n andes-prod

# Verificar
kubectl rollout status deployment/api -n andes-prod
```

## 📊 Monitoreo

### Logs

```bash
# Logs de API
kubectl logs -f deployment/api -n andes-prod

# Logs de Frontend
kubectl logs -f deployment/frontend -n andes-prod

# Logs de base de datos
kubectl logs -f statefulset/postgres -n andes-prod
```

### Métricas

```bash
# Métricas de nodos
kubectl top nodes

# Métricas de pods
kubectl top pods -n andes-prod

# Estado del HPA
kubectl get hpa -n andes-prod
```

### CloudWatch (Opcional)

Habilitar Container Insights:
```bash
aws eks update-cluster-config \
  --name andes-eks-concaflores \
  --region us-east-1 \
  --logging '{"clusterLogging":[{"types":["api","audit","authenticator","controllerManager","scheduler"],"enabled":true}]}'
```

## 🔄 CI/CD con GitHub Actions

### Configuración

1. **Crear rol IAM para GitHub Actions OIDC**:

```bash
# El rol debe tener permisos para:
# - ECR (push images)
# - EKS (update kubeconfig, kubectl access)
```

2. **Configurar secrets en GitHub**:
   - `AWS_ACCOUNT_ID`: Tu ID de cuenta AWS

3. **El pipeline se ejecuta automáticamente** en cada push a `main`

### Workflow

El pipeline:
1. Construye imágenes Docker
2. Publica a ECR con versionado automático
3. Actualiza deployments en EKS
4. Verifica rollout exitoso

## 🧹 Destrucción Completa

**IMPORTANTE**: Ejecutar al finalizar para evitar cargos

```bash
cd scripts
chmod +x destroy.sh
./destroy.sh
```

Este script:
1. Elimina todos los recursos de Kubernetes (Ingress, ALB, etc.)
2. Espera a que el ALB se elimine
3. Ejecuta `terraform destroy`
4. Verifica recursos huérfanos
5. Los elimina si es necesario

**Verificación manual**:
1. AWS Console > EC2 > Load Balancers → Debe estar vacío
2. VPC > NAT Gateways → Debe estar vacío
3. EC2 > Volumes → No deben haber volúmenes del proyecto
4. EKS > Clusters → El clúster debe estar eliminado

## 💰 Control de Costos

**Estimación de costos (24/7)**:
- EKS Cluster: ~$73/mes
- 2x t3.small nodes: ~$30/mes
- NAT Gateway: ~$33/mes
- ALB: ~$18/mes
- EBS (5Gi): ~$0.50/mes
- **Total**: ~$155/mes

**Para minimizar costos**:
- ✅ Destruir ambiente después de cada sesión
- ✅ Usar solo 1 NAT Gateway
- ✅ Usar nodos t3.small (elegibles para free tier)
- ✅ Configurar AWS Budget con alerta a $10
- ✅ Revisar AWS Billing diariamente

**Configurar Budget**:
```bash
aws budgets create-budget \
  --account-id $AWS_ACCOUNT_ID \
  --budget file://budget.json \
  --notifications-with-subscribers file://notifications.json
```

## 📝 Evidencias para el Informe

### Fase 1 - Red Base
- Screenshot de `terraform plan`
- Screenshot de VPC en AWS Console

### Fase 2 - Clúster EKS
- Output de `kubectl get nodes -o wide`

### Fase 3 - Complementos
- Output de `kubectl get pods -n kube-system`
- Output de `kubectl top nodes`

### Fase 4 - Imágenes ECR
- Screenshot de repositorios ECR con escaneo de vulnerabilidades

### Fase 5 - Despliegue
- Output de `kubectl get all -n andes-prod`
- Screenshot de crear y listar productos

### Fase 6 - Ingress
- Screenshot de la aplicación en el navegador
- Output de `kubectl describe ingress -n andes-prod`

### Fase 7 - HPA
- Output de `kubectl get hpa -w` durante prueba de carga
- Resultados de k6 load test

### Fase 8 - Actualización y Rollback
- Output del curl loop sin errores
- Screenshots de pods en `ErrImagePull`
- Output de `kubectl rollout history`

### Fase 9 - CI/CD
- Screenshot de GitHub Actions exitoso
- Screenshot de logs en CloudWatch

## 🔍 Troubleshooting

### ALB no se crea
- Verificar AWS Load Balancer Controller: `kubectl get pods -n kube-system`
- Ver logs: `kubectl logs -n kube-system deployment/aws-load-balancer-controller`

### HPA no escala
- Verificar metrics-server: `kubectl get deployment metrics-server -n kube-system`
- Verificar que el Deployment tenga `resources.requests.cpu`

### Pods en CrashLoopBackOff
- Ver logs: `kubectl logs <pod-name> -n andes-prod`
- Describir pod: `kubectl describe pod <pod-name> -n andes-prod`

### Database connection failed
- Verificar Secret: `kubectl get secret db-credentials -n andes-prod -o yaml`
- Verificar Service: `kubectl get svc postgres-service -n andes-prod`

## 📚 Recursos

- [Amazon EKS User Guide](https://docs.aws.amazon.com/eks/latest/userguide/)
- [EKS Best Practices Guide](https://aws.github.io/aws-eks-best-practices/)
- [AWS Load Balancer Controller](https://kubernetes-sigs.github.io/aws-load-balancer-controller/)
- [Kubernetes HPA Documentation](https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/)

## 📧 Contacto

**Alumno**: ConcaFlores  
**Curso**: Kubernetes y DevOps  
**Profesor**: jean.simon@vallegrande.edu.pe

---

## 🎥 Video de Demostración

> **IMPORTANTE**: El profesor requiere un video de 5-8 minutos mostrando el proyecto.

### 📹 Link del Video

**🎬 [VER VIDEO AQUÍ](https://drive.google.com/file/d/1eQCmZDRX1fewfDW1c1UQTls8XTgz9x8f/view?usp=sharing)** ← _Video de demostración completa_

**Duración**: 5-8 minutos  
**Plataforma**: Google Drive (público con el link)

### 📋 Contenido del Video

1. **Introducción (30 seg)**
   - Presentación personal y del proyecto
   - Objetivos de la práctica

2. **Revisión del Código (2 min)**
   - Mostrar estructura de carpetas
   - Terraform en `/infra` (vpc.tf, eks.tf, ecr.tf)
   - Manifiestos K8s en `/k8s`
   - Pipeline CI/CD en `.github/workflows`

3. **Demostración Funcional (2-3 min)**
   - Aplicación corriendo en localhost
   - Crear productos nuevos
   - Listar productos guardados
   - Verificar datos en PostgreSQL

4. **Arquitectura (1-2 min)**
   - Explicar diagrama de arquitectura AWS EKS
   - Mostrar equivalencia local vs producción
   - Explicar flujo de datos

5. **Conclusiones (30 seg)**
   - Aprendizajes clave
   - Desafíos superados

### 🎬 Guía de Grabación

**Herramientas sugeridas**:
- OBS Studio (gratis, profesional)
- Loom (fácil, 5 min gratis)
- PowerPoint con grabación de pantalla
- Zoom (grabar reunión contigo mismo)

**Checklist antes de grabar**:
- [ ] Tener todos los servicios corriendo: `docker compose up -d`
- [ ] Abrir VS Code con el proyecto
- [ ] Tener navegador en http://localhost
- [ ] Tener PowerShell con prompt limpio
- [ ] Cerrar aplicaciones innecesarias
- [ ] Desactivar notificaciones
- [ ] Usar micrófono decente

**Script recomendado**: Ver [`docs/GUIA-VIDEO.md`](docs/GUIA-VIDEO.md)

## 🚀 Despliegue Realizado

### Ambiente de Testing Local (Docker Compose)

Debido a limitaciones de créditos AWS, el proyecto se desarrolló y probó completamente en un ambiente local que **replica fielmente** la arquitectura EKS:

**Componentes desplegados**:
- ✅ PostgreSQL 16 (simula RDS/StatefulSet)
- ✅ API REST Node.js + Express (2 réplicas simuladas)
- ✅ Frontend Nginx (2 réplicas simuladas)
- ✅ Networking completo con Docker Compose
- ✅ Volúmenes persistentes para la BD
- ✅ Health checks y probes
- ✅ ConfigMaps y Secrets (variables de entorno)

**URLs de acceso**:
- Frontend: http://localhost
- API: http://localhost:3000
- PostgreSQL: localhost:5432

### Cómo Levantar el Proyecto Localmente

```powershell
# 1. Levantar todos los servicios
docker compose up -d --build

# 2. Verificar que todo esté corriendo
docker compose ps

# 3. Ver logs
docker compose logs -f

# 4. Acceder a la aplicación
# Frontend: http://localhost
# API: http://localhost:3000/api/products
```

### Capturas de Pantalla

Ver carpeta `docs/` para evidencias completas:
- ✅ Servicios corriendo (`docker compose ps`)
- ✅ Aplicación web funcionando
- ✅ API devolviendo JSON
- ✅ Productos guardados en PostgreSQL
- ✅ Logs de la aplicación

## 📊 Equivalencia Local vs AWS EKS

| Componente Local | Equivalente en AWS EKS |
|------------------|------------------------|
| Docker Compose Network | VPC + Subredes Privadas |
| `andes-postgres` container | StatefulSet + PVC + EBS |
| `andes-api` container | Deployment (2-6 réplicas) + HPA |
| `andes-frontend` container | Deployment (2 réplicas) |
| Port mapping 80:8080 | ALB + Ingress |
| Docker volumes | PersistentVolumeClaim |
| Environment variables | ConfigMap + Secret |

**Código preparado para AWS**:
- ✅ Manifiestos K8s listos en `k8s/`
- ✅ Terraform IaC en `infra/`
- ✅ Dockerfiles optimizados (multi-stage, non-root)
- ✅ Pipeline CI/CD en `.github/workflows/`
- ✅ Scripts de despliegue automatizado

## 📝 Informe Completo

Ver: [`docs/INFORME-ESTRUCTURA.md`](docs/INFORME-ESTRUCTURA.md)

**Contiene**:
- Arquitectura del sistema
- Decisiones de diseño
- Evidencias de todas las fases
- Respuestas a preguntas de comprensión
- Problemas encontrados y soluciones

## 👤 Autor

**Alumno**: Mathew ConcaFlores  
**Curso**: Kubernetes y DevOps  
**Sesión**: S09 | AP7  
**Profesor**: jean.simon@vallegrande.edu.pe

**Repositorio**: https://github.com/concaflores/andes-eks-ConcaFlores
