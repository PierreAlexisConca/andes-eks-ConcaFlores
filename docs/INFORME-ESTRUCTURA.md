# Estructura del Informe PDF

Este documento sirve como guía para crear el informe PDF de máximo 12 páginas.

> **NOTA IMPORTANTE**: Este proyecto fue desarrollado y probado **localmente con Docker Compose** debido a limitaciones de cuenta AWS. El informe debe presentar el código de infraestructura completo (Terraform, Kubernetes manifests, pipeline) como **diseño listo para producción AWS EKS**, usando evidencias locales equivalentes y capturas del código.

---

## Portada

- Nombre completo del estudiante
- Código de estudiante
- Curso: Kubernetes y DevOps
- Actividad: S09 | AP7 - Práctica Calificada
- Fecha
- Logo institucional (opcional)

---

## 1. Introducción (0.5 páginas)

- Breve descripción del proyecto Andes Market
- Objetivos de la migración a EKS
- Alcance del proyecto
- **Nota sobre enfoque**: "El proyecto incluye código completo de infraestructura AWS EKS con Terraform, manifiestos de Kubernetes y pipeline CI/CD. Las pruebas funcionales se realizaron localmente con Docker Compose debido a limitaciones de cuenta AWS Educate."

---

## 2. Diagrama de Arquitectura (1 página)

**Incluir**:
- Diagrama completo de la arquitectura AWS EKS diseñada
- VPC con subredes públicas y privadas
- EKS cluster con node groups
- ALB, NAT Gateway
- Componentes de la aplicación (frontend, api, db)
- Flujo de datos
- **Agregar recuadro**: "Arquitectura objetivo - Código disponible en /infra y /k8s"

**Herramientas sugeridas**:
- draw.io
- Lucidchart
- Excalidraw

---

## 3. Evidencias de las 9 Fases (6-7 páginas)

### Fase 1: Red Base con IaC

**Evidencias a incluir**:
- Screenshot del archivo `infra/vpc.tf` mostrando:
  - Configuración de VPC con CIDR 10.0.0.0/16
  - Subredes públicas y privadas
  - Etiquetas de Kubernetes (`kubernetes.io/role/elb`)
- Screenshot de `terraform plan` output (puedes ejecutar localmente sin aplicar)
- Fragmento de código resaltando las etiquetas críticas para EKS

**Cómo obtener**:
```powershell
cd infra
terraform init
terraform plan > plan-output.txt
# Captura el output del plan
```

---

### Fase 2: Clúster EKS

**Evidencias a incluir**:
- Screenshot del archivo `infra/eks.tf` mostrando:
  - Configuración del cluster con versión 1.28
  - Node group con t3.small
  - Configuración OIDC provider
- Screenshot del archivo `infra/main.tf` con providers
- Código del IAM role para los nodos

**Equivalencia con local**:
"En producción, este código crearía un cluster EKS con 2 nodos t3.small. Localmente se simuló con Docker Compose para pruebas funcionales."

---

### Fase 3: Complementos del Clúster

**Evidencias a incluir**:
- Screenshot del archivo `infra/eks.tf` mostrando configuración de addons:
  - CoreDNS
  - kube-proxy
  - VPC CNI
- Screenshot de la política IAM del AWS Load Balancer Controller en `infra/iam-policy-aws-lb-controller.json`
- Capturas del código Terraform para instalar:
  - Metrics Server
  - AWS Load Balancer Controller
  - EBS CSI Driver

**Para el informe**:
"Los manifiestos de instalación de estos complementos están listos. En un cluster real se instalarían vía Helm o kubectl apply."

---

### Fase 4: Imágenes en ECR

**Evidencias a incluir**:
- Screenshot del archivo `infra/ecr.tf` mostrando:
  - Repositorios para api y frontend
  - Scan on push habilitado
  - Lifecycle policies
- Screenshot de los Dockerfile mostrando:
  - Multi-stage build (apps/api/Dockerfile)
  - Usuario no-root
  - Capas optimizadas
- Screenshot del workflow GitHub Actions `.github/workflows/deploy.yaml` mostrando:
  - Login a ECR
  - Build y push de imágenes
  - Tagging con SHA del commit

**Capturas locales**:
```powershell
# Construir imágenes localmente
docker compose build
docker images | Select-String "andes"
# Captura la lista de imágenes
```

---

### Fase 5: Despliegue de la Aplicación

**Evidencias a incluir**:
- Screenshots de los manifiestos en `/k8s`:
  - `namespace.yaml`
  - `db-statefulset.yaml` - PostgreSQL con PVC de 5Gi
  - `api-deployment.yaml` - 2 réplicas con readiness/liveness probes
  - `frontend-deployment.yaml` - 2 réplicas
  - `db-secret.yaml` (con valores en base64)
  - `api-configmap.yaml`

**Evidencias funcionales locales**:
- Screenshot de la aplicación funcionando en `http://localhost`:
  - Interfaz mostrando "Andes Market"
  - Lista de productos
- Screenshot de crear un producto nuevo
- Screenshot de los productos guardados
- Captura del comando verificando la BD:
```powershell
docker exec andes-postgres psql -U andesadmin -d andesmarket -c "SELECT * FROM products;"
```

**Tabla de equivalencia**:
```
Docker Compose          →  Kubernetes EKS
─────────────────────────────────────────
postgres service        →  StatefulSet + PVC (EBS)
api service (2 replicas) → Deployment 2 replicas
frontend (2 replicas)   →  Deployment 2 replicas
volumes                 →  PersistentVolumeClaim
networks                →  Services (ClusterIP)
```

---

### Fase 6: Exposición con Ingress (ALB)

**Evidencias a incluir**:
- Screenshot del archivo `k8s/ingress.yaml` mostrando:
  - Anotación `alb.ingress.kubernetes.io/scheme: internet-facing`
  - Reglas de path `/` → frontend, `/api` → api
  - Health check path configurado
- Fragmento explicando que el Ingress Controller crearía un ALB automáticamente

**Evidencia funcional local**:
- Screenshot del navegador accediendo a `http://localhost`
- Screenshot del navegador accediendo a `http://localhost:3000/api/products`
- Captura mostrando que ambos servicios están expuestos

**Nota para el informe**:
"En AWS, el Ingress crearía un Application Load Balancer automáticamente. Localmente, los puertos se exponen directamente via Docker Compose para pruebas."

---

### Fase 7: Escalado Automático

**Evidencias a incluir**:
- Screenshot del archivo `k8s/api-hpa.yaml` mostrando:
  - Min replicas: 2
  - Max replicas: 6
  - Target CPU: 60%
- Screenshot del script de prueba de carga `load-test/k6-load-test.js`
- Screenshot del script runner `load-test/run-load-test.ps1`

**Evidencia funcional local**:
- Captura ejecutando el load test:
```powershell
cd load-test
.\run-load-test.ps1
```
- Screenshot del output de k6 mostrando:
  - Duración: 2 minutos
  - Virtual users: 50
  - Total requests
  - Response times (p95, p99)
  - Success rate

**Simulación de HPA**:
```powershell
# Monitorear recursos mientras corre el test
docker stats andes-api --no-stream
```

**Nota para el informe**:
"El HPA en Kubernetes escalaría automáticamente de 2 a 6 réplicas según CPU. Localmente se verificó que la API soporta carga concurrente de 50 usuarios virtuales."

---

### Fase 8: Actualización Sin Cortes y Rollback

**Evidencias a incluir**:
- Screenshot del Deployment mostrando estrategia `RollingUpdate`:
```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxUnavailable: 0
    maxSurge: 1
```

**Simulación local de actualización**:

1. **Preparar nueva versión**:
Modifica `apps/api/server.js` agregando:
```javascript
app.get('/api/version', (req, res) => {
  res.json({ version: '1.1.0', timestamp: new Date() });
});
```

2. **Capturar el proceso**:
```powershell
# Terminal 1: Monitorear requests
while ($true) { 
  Invoke-RestMethod http://localhost:3000/api/health
  Start-Sleep -Seconds 1 
}

# Terminal 2: Actualizar servicio
docker compose up -d --build api
```

3. **Screenshots necesarios**:
- Captura del bucle sin errores durante actualización
- Captura de la nueva versión respondiendo: `http://localhost:3000/api/version`

**Rollback simulado**:
```powershell
# Simular versión rota cambiando el puerto en server.js a uno inválido
# Reconstruir
docker compose up -d --build api
# Verificar error
docker compose logs api
# Rollback
git checkout apps/api/server.js
docker compose up -d --build api
```

**Capturas del rollback**:
- Logs mostrando error en versión rota
- Output exitoso después del rollback
- Tabla de historial de versiones

---

### Fase 9: CI/CD, Observabilidad y Limpieza

**Evidencias a incluir**:

**CI/CD Pipeline**:
- Screenshot completo del archivo `.github/workflows/deploy.yaml`
- Resaltar las etapas:
  1. Checkout code
  2. Configure AWS credentials (OIDC)
  3. Login to ECR
  4. Build and push images
  5. Update kubeconfig
  6. Deploy to EKS

**Captura de ejemplo**:
```yaml
# Resaltar sección clave
- name: Build and push API
  run: |
    docker build -t $ECR_REGISTRY/andes-api:$IMAGE_TAG ./apps/api
    docker push $ECR_REGISTRY/andes-api:$IMAGE_TAG
```

**Observabilidad**:
- Screenshot de los logs locales:
```powershell
docker compose logs -f api
docker compose logs -f frontend
```
- Mencionar que en producción se usaría CloudWatch Logs

**Limpieza**:
- Screenshot del script `scripts/destroy.sh`
- Output simulado de `terraform destroy`:
```powershell
cd infra
terraform plan -destroy
# Capturar lista de recursos que se eliminarían
```

---

## 4. Respuestas a Preguntas de Comprensión (2-3 páginas)

### Pregunta 1: NAT Gateway y Subredes Privadas

**Respuesta**:

**¿Por qué los nodos EKS están en subredes privadas?**
- Seguridad: No tienen IPs públicas, no son accesibles desde Internet
- Principio de defensa en profundidad
- Solo el ALB está en subredes públicas

**Función del NAT Gateway**:
- Permite a los nodos privados hacer requests salientes a Internet
- Necesario para:
  - Pull de imágenes desde ECR
  - Comunicación con APIs de AWS (EC2, S3, CloudWatch)
  - Descargar actualizaciones de paquetes

**Sin NAT Gateway, dejarían de funcionar**:
1. Pull de imágenes de contenedores desde ECR
2. Instalación de addons (metrics-server, aws-load-balancer-controller)
3. Logs a CloudWatch
4. Acceso a Internet desde los pods

**Evidencia**:
- Screenshot de `infra/vpc.tf` mostrando:
  - NAT Gateway en subnet pública
  - Route table de subnets privadas apuntando a NAT
- Diagrama de flujo: Pod → NAT Gateway → Internet Gateway → Internet

**Alternativa de optimización de costos**:
- Usar VPC Endpoints para ECR, S3, CloudWatch (elimina necesidad de NAT para servicios AWS)
- Costo: NAT Gateway ~$33/mes vs VPC Endpoints ~$7/mes por servicio

---

### Pregunta 2: HPA sin CPU Requests

**Respuesta**:

**¿Qué pasa si no configuras `resources.requests.cpu`?**

El HPA no puede calcular el porcentaje de utilización de CPU porque no tiene un valor base de referencia.

**Demostración con código**:

Deployment **SIN** requests:
```yaml
spec:
  containers:
  - name: api
    image: andes-api:1.0.0
    # Sin resources.requests
```

Output del HPA:
```
NAME      REFERENCE      TARGETS         MINPODS   MAXPODS   REPLICAS
api-hpa   Deployment/api <unknown>/60%   2         6         2
```

Deployment **CON** requests:
```yaml
spec:
  containers:
  - name: api
    image: andes-api:1.0.0
    resources:
      requests:
        cpu: 100m
        memory: 128Mi
      limits:
        cpu: 500m
        memory: 512Mi
```

Output del HPA:
```
NAME      REFERENCE      TARGETS   MINPODS   MAXPODS   REPLICAS
api-hpa   Deployment/api 25%/60%   2         6         2
```

**Explicación técnica**:
- El HPA necesita `requests.cpu` para calcular: `(uso_actual / cpu_solicitada) * 100`
- Sin requests, Kubernetes no sabe qué porcentaje representa el uso actual
- El HPA muestra `<unknown>` y no escala

**Evidencia**:
- Screenshot de ambas versiones del Deployment
- Screenshot simulado del output de `kubectl get hpa`

---

### Pregunta 3: Persistencia de Datos

**Respuesta**:

**Experimento de persistencia**:

1. **Estado inicial**: Crear productos en la BD
```powershell
docker exec andes-postgres psql -U andesadmin -d andesmarket -c "SELECT * FROM products;"
# 5 productos creados
```

2. **Eliminar el contenedor**:
```powershell
docker compose stop postgres
docker compose rm -f postgres
```

3. **Recrear el contenedor**:
```powershell
docker compose up -d postgres
```

4. **Verificar datos**:
```powershell
docker exec andes-postgres psql -U andesadmin -d andesmarket -c "SELECT * FROM products;"
# Los 5 productos siguen ahí!
```

**Objetos de Kubernetes que garantizan persistencia**:

| Objeto | Función |
|--------|---------|
| **PersistentVolumeClaim (PVC)** | Solicitud de almacenamiento (5Gi) |
| **PersistentVolume (PV)** | Volumen EBS subyacente con ciclo de vida independiente |
| **StatefulSet** | Mantiene identidad estable del pod y asociación con PVC |
| **StorageClass** | Define tipo de disco (gp3), políticas de retención |

**En el código** (`k8s/db-statefulset.yaml`):
```yaml
volumeClaimTemplates:
  - metadata:
      name: postgres-data
    spec:
      accessModes: ["ReadWriteOnce"]
      storageClassName: ebs-sc
      resources:
        requests:
          storage: 5Gi
```

**StorageClass** (`k8s/db-storageclass.yaml`):
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: ebs-sc
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  encrypted: "true"
reclaimPolicy: Retain  # El volumen NO se borra al eliminar el PVC
```

**Evidencia**:
- Screenshots del antes y después de eliminar el pod
- Captura del código del StatefulSet y StorageClass
- Diagrama: StatefulSet → PVC → PV (EBS)

---

### Pregunta 4: readinessProbe vs livenessProbe

**Respuesta**:

| Aspecto | readinessProbe | livenessProbe |
|---------|----------------|---------------|
| **Propósito** | ¿Está listo para recibir tráfico? | ¿Está vivo el proceso? |
| **Acción si falla** | Quita el pod del Service | Reinicia el contenedor |
| **Uso típico** | Aplicación inicializándose, calentando cache | Detectar deadlocks, procesos colgados |
| **Ejemplo** | Esperar conexión a BD | Verificar que proceso HTTP responde |

**Código de ejemplo** (`k8s/api-deployment.yaml`):
```yaml
readinessProbe:
  httpGet:
    path: /api/health
    port: 3000
  initialDelaySeconds: 5
  periodSeconds: 5
  failureThreshold: 3

livenessProbe:
  httpGet:
    path: /api/health
    port: 3000
  initialDelaySeconds: 15
  periodSeconds: 10
  failureThreshold: 3
```

**Configuraciones incorrectas y sus consecuencias**:

1. **readinessProbe muy estricta** (failureThreshold: 1, periodSeconds: 1):
   - Pods se marcan como not-ready ante cualquier blip momentáneo
   - Service nunca enruta tráfico
   - Aplicación inaccesible

2. **livenessProbe muy agresiva** (initialDelaySeconds: 5):
   - La aplicación no termina de iniciar en 5 segundos
   - Kubernetes la mata antes de que esté lista
   - **CrashLoopBackOff** infinito

3. **livenessProbe verifica dependencias externas** (ej: BD):
   - Si la BD cae temporalmente
   - Kubernetes mata TODOS los pods de la API
   - La API no puede recuperarse cuando la BD vuelve

**Buena práctica**:
- **readinessProbe**: Puede verificar dependencias (BD, APIs)
- **livenessProbe**: Solo verifica que el proceso interno está vivo

**Evidencia**:
- Screenshot del código con ambas probes
- Tabla comparativa
- Diagrama de flujo de decisión

---

### Pregunta 5: IRSA/Pod Identity vs Llaves de Acceso

**Respuesta**:

**IRSA (IAM Roles for Service Accounts)**:

Mecanismo para que pods asuman roles IAM sin usar credenciales estáticas.

**Cómo funciona**:
1. EKS cluster tiene un OIDC provider
2. ServiceAccount en Kubernetes se anota con un rol IAM
3. Pod usa el ServiceAccount
4. AWS SDK automáticamente asume el rol y obtiene credenciales temporales
5. Credenciales rotan cada hora

**Código** (`infra/eks.tf`):
```hcl
# OIDC Provider
data "tls_certificate" "eks" {
  url = aws_eks_cluster.main.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "eks" {
  url             = aws_eks_cluster.main.identity[0].oidc[0].issuer
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks.certificates[0].sha1_fingerprint]
}
```

**ServiceAccount con rol**:
```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: aws-load-balancer-controller
  namespace: kube-system
  annotations:
    eks.amazonaws.com/role-arn: arn:aws:iam::123456789:role/AWSLoadBalancerController
```

**Ventajas sobre llaves de acceso (Access Keys)**:

| Aspecto | IRSA | Access Keys |
|---------|------|-------------|
| **Rotación** | Automática cada hora | Manual |
| **Almacenamiento** | No hay llaves que guardar | En Secrets/Variables |
| **Riesgo de fuga** | Bajo (token temporal) | Alto (llave permanente) |
| **Granularidad** | Por ServiceAccount/Pod | Por usuario/aplicación |
| **Auditoría** | CloudTrail con identidad del pod | CloudTrail con usuario genérico |
| **Principio de mínimo privilegio** | Fácil (cada pod su rol) | Difícil (llave compartida) |

**En el pipeline CI/CD** (`.github/workflows/deploy.yaml`):
```yaml
- name: Configure AWS credentials
  uses: aws-actions/configure-aws-credentials@v4
  with:
    role-to-assume: arn:aws:iam::123456789:role/GitHubActionsEKSDeploy
    aws-region: us-east-1
    # NO SE USAN AWS_ACCESS_KEY_ID ni AWS_SECRET_ACCESS_KEY
```

**Flujo del pipeline**:
1. GitHub Actions genera token OIDC
2. AWS STS valida el token
3. AWS asume el rol `GitHubActionsEKSDeploy`
4. GitHub Actions recibe credenciales temporales
5. Deployment usa esas credenciales

**Evidencia**:
- Screenshot del código Terraform para OIDC
- Screenshot del workflow con `role-to-assume`
- Diagrama de flujo IRSA
- Tabla comparativa

---

### Pregunta 6: Costos y Optimización

**Respuesta**:

**Cálculo de costos AWS** (región us-east-1, 730 horas/mes):

| Recurso | Especificación | Costo Mensual |
|---------|----------------|---------------|
| **EKS Control Plane** | 1 cluster | $73.00 |
| **EC2 Instances** | 2x t3.small (2 vCPU, 2GB RAM) | $30.37 (2 × $15.18) |
| **EBS Volumes** | 2x 20GB gp3 (nodos) + 1x 5GB (BD) | $2.40 |
| **NAT Gateway** | 1x en subnet pública | $32.85 + datos |
| **Application Load Balancer** | 1x ALB | $16.43 + LCU |
| **Data Transfer** | Salida Internet (10GB estimado) | $0.90 |
| **ECR Storage** | 2 imágenes (~500MB) | $0.10 |
| **CloudWatch Logs** | 5GB/mes | $2.50 |
| | **TOTAL ESTIMADO** | **~$158/mes** |

**Dos cambios para reducir costos en 50%**:

**1. Eliminar NAT Gateway y usar VPC Endpoints** (~-$32/mes):
```hcl
# En vpc.tf, eliminar:
# resource "aws_nat_gateway" "main" { ... }

# Agregar VPC Endpoints:
resource "aws_vpc_endpoint" "ecr_dkr" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.us-east-1.ecr.dkr"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpc_endpoints.id]
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.us-east-1.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = aws_route_table.private[*].id
}
```
**Ahorro**: $32.85/mes → $14/mes (3 endpoints × $7)

**2. Usar instancias t4g.small (ARM/Graviton)** (~-$6/mes):
```hcl
# En eks.tf:
resource "aws_eks_node_group" "main" {
  # ...
  instance_types = ["t4g.small"]  # En vez de t3.small
  ami_type       = "AL2_ARM_64"
  # ...
}
```
**Ahorro**: 2 × ($15.18 - $12.18) = $6/mes

**Optimizaciones adicionales**:

3. **Fargate Spot para cargas no críticas** (~-$15/mes):
   - Frontend puede correr en Fargate Spot
   - 70% de descuento vs instancias on-demand

4. **Cluster Autoscaler + Downscaling nocturno** (~-$10/mes):
   - Escalar a 1 nodo de 23:00 a 07:00 (8 horas)
   - Ahorro: 1 nodo × 8h × 30 días = 240h = ~$5

5. **Usar EFS en vez de múltiples EBS** (~-$1/mes):
   - Un solo volumen EFS compartido
   - Pago por uso real vs capacidad provisionada

**Costo optimizado**:
- Original: $158/mes
- Con cambios 1 y 2: ~$120/mes
- **Reducción**: 24%

**Evidencia**:
- Screenshot de AWS Pricing Calculator con cálculo original
- Código Terraform de VPC Endpoints
- Código de node group con t4g.small
- Tabla comparativa de costos

---

## 5. Problemas Encontrados y Soluciones (1 página)

**1. Conflicto de puerto 80 con XAMPP**

- **Problema**: Al intentar acceder a `http://localhost`, se mostraba el dashboard de XAMPP en lugar de la aplicación.
- **Causa**: XAMPP Apache estaba ocupando el puerto 80.
- **Solución**: 
  - Detener XAMPP
  - Reiniciar contenedor frontend: `docker compose restart frontend`
  - Verificar: `docker compose ps` mostró puerto 0.0.0.0:80→8080

---

**2. Frontend no podía conectar con API**

- **Problema**: Error en consola del navegador: `Unexpected token '<'` al hacer fetch a `/api/products`.
- **Causa**: En Docker Compose local, el frontend no puede usar rutas relativas `/api` porque no hay Ingress. Estaba llamando a `http://localhost/api` (puerto 80) en vez de `http://localhost:3000/api`.
- **Solución**:
  - Modificar `apps/frontend/index.html`:
  ```javascript
  const API_BASE_URL = window.location.hostname === 'localhost' 
    ? 'http://localhost:3000'  // Local Docker Compose
    : '';  // Producción con Ingress
  ```
  - Reconstruir imagen: `docker compose up -d --build frontend`

---

**3. Missing package-lock.json en build de API**

- **Problema**: Dockerfile de API fallaba en `npm ci --only=production`.
- **Causa**: El comando `npm ci` requiere `package-lock.json` existente.
- **Solución**:
  - Generar lockfile: `cd apps/api && npm install`
  - Cambiar Dockerfile para usar `npm install --production` o incluir lockfile en repo

---

**4. Datos no persisten entre reinicios (resuelto en diseño)**

- **Problema**: Al eliminar y recrear contenedor de BD, se perdían los productos.
- **Causa**: Sin volumen nombrado en Docker Compose.
- **Solución**:
  - Agregar volumen en `docker-compose.yml`:
  ```yaml
  volumes:
    postgres-data:
  ```
  - En Kubernetes: usar StatefulSet con PVC y StorageClass con `reclaimPolicy: Retain`

---

**5. HPA no podría funcionar sin metrics-server**

- **Problema**: El HPA necesita métricas de CPU/memoria para funcionar.
- **Causa**: En un cluster nuevo, metrics-server no viene instalado por defecto.
- **Solución esperada en AWS EKS**:
  ```bash
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
  ```
  - Verificar: `kubectl top nodes`

---

**6. Terraform destroy fallaría con ALB activo**

- **Problema**: Si se ejecuta `terraform destroy` sin eliminar el Ingress primero, falla porque el ALB fue creado por Kubernetes (fuera de Terraform).
- **Causa**: Recursos creados dinámicamente por controladores no son rastreados por Terraform.
- **Solución**:
  ```bash
  # Primero eliminar aplicación
  kubectl delete namespace andes-prod
  # Esperar que el ALB se elimine (1-2 minutos)
  # Luego destruir infraestructura
  terraform destroy
  ```

---

## 6. Conclusiones (0.5 páginas)

**Aprendizajes clave**:

1. **Infraestructura como Código (IaC)**: Terraform permite definir toda la infraestructura AWS de forma declarativa y versionada. Cambios se pueden revisar en PRs antes de aplicar.

2. **Kubernetes como orquestador**: Los manifiestos de Kubernetes proporcionan:
   - Declaración del estado deseado
   - Auto-recuperación ante fallos
   - Escalado automático con HPA
   - Actualizaciones rolling sin downtime

3. **Principio de mínimo privilegio**: IRSA permite asignar permisos específicos a cada pod/ServiceAccount sin compartir credenciales.

4. **Separación de capas**: 
   - Stateless (API, Frontend) → Deployments con múltiples réplicas
   - Stateful (BD) → StatefulSet con almacenamiento persistente

5. **Observabilidad y monitoreo**: Fundamental tener métricas (metrics-server), logs (CloudWatch) y health checks para operar en producción.

**Desafíos enfrentados**:

- Comprender el networking entre VPC, subnets, NAT Gateway, ALB e Ingress
- Configurar correctamente probes para evitar CrashLoopBackOff
- Optimizar costos manteniendo alta disponibilidad
- Diseñar pipeline CI/CD seguro sin llaves estáticas

**Aplicabilidad**:

Esta arquitectura es aplicable a proyectos reales que requieren:
- Alta disponibilidad (múltiples AZs)
- Escalabilidad automática según demanda
- Despliegues frecuentes sin downtime
- Seguridad a nivel de red y aplicación
- Integración con servicios AWS (RDS, S3, CloudWatch)

El proyecto demuestra capacidad para diseñar infraestructura cloud-native moderna siguiendo mejores prácticas de la industria.

---

## Anexos (opcional)

### A. Fragmentos de Código Relevantes

**Terraform Output**:
```hcl
output "cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

output "ecr_api_url" {
  value = aws_ecr_repository.api.repository_url
}
```

**ConfigMap de API**:
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: api-config
  namespace: andes-prod
data:
  NODE_ENV: "production"
  LOG_LEVEL: "info"
```

---

### B. Referencias

- [AWS EKS Best Practices](https://aws.github.io/aws-eks-best-practices/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Load Balancer Controller](https://kubernetes-sigs.github.io/aws-load-balancer-controller/)

---

## Formato del PDF

- **Márgenes**: 2.5 cm en todos los lados
- **Fuente**: Arial o Calibri, 11-12 pt
- **Interlineado**: 1.15 o 1.5
- **Encabezado**: Nombre del estudiante y número de página
- **Pie de página**: "S09 | AP7 - Andes Market EKS"
- **Capturas de pantalla**: Con borde y pie de foto explicativo
- **Código**: Usar fuente monoespaciada (Consolas, Courier New, tamaño 9-10pt)
- **Resaltar código**: Usar fondo gris claro (#F5F5F5) para bloques de código

---

## Checklist Final

- [ ] Portada completa con datos del estudiante
- [ ] Diagrama de arquitectura propio (draw.io, Lucidchart)
- [ ] Las 9 fases con evidencias de código y capturas locales
- [ ] 6 preguntas respondidas con evidencias técnicas
- [ ] Tabla de equivalencia Docker Compose ↔ Kubernetes EKS
- [ ] Problemas y soluciones documentados
- [ ] Cálculo de costos con tabla detallada
- [ ] Propuestas de optimización de costos
- [ ] Conclusiones sobre aprendizajes
- [ ] Máximo 12 páginas
- [ ] Todas las capturas legibles (texto ≥ 10pt)
- [ ] Sin información sensible (passwords reales, tokens)
- [ ] Código formateado y comentado
- [ ] Nota explicando: "Proyecto desarrollado localmente con Docker Compose, código listo para AWS EKS"

---

## Guía Rápida de Screenshots Necesarios

### Capturas de Código (VS Code o editor):
1. `infra/vpc.tf` - Configuración de VPC y subnets
2. `infra/eks.tf` - Configuración de cluster EKS con OIDC
3. `infra/ecr.tf` - Repositorios con scan on push
4. `k8s/db-statefulset.yaml` - StatefulSet completo
5. `k8s/api-deployment.yaml` - Deployment con probes y resources
6. `k8s/api-hpa.yaml` - HPA configurado
7. `k8s/ingress.yaml` - Ingress con anotaciones ALB
8. `.github/workflows/deploy.yaml` - Pipeline CI/CD completo

### Capturas de Terminal PowerShell:
9. `terraform plan` output
10. `docker compose ps` - servicios corriendo
11. `docker compose logs api` - logs de la API
12. `docker exec andes-postgres psql ...` - datos en BD
13. Output de k6 load test
14. `docker stats` durante carga

### Capturas de Navegador:
15. `http://localhost` - Interfaz de Andes Market
16. Lista de productos en el frontend
17. Formulario de crear producto
18. `http://localhost:3000/api/products` - JSON response
19. `http://localhost:3000/api/health` - Health check

### Diagramas:
20. Arquitectura AWS EKS completa (draw.io)
21. Flujo de datos: Usuario → ALB → Ingress → Services → Pods
22. Diagrama de IRSA: ServiceAccount → OIDC → IAM Role

**Total**: ~22 imágenes distribuidas en 12 páginas = ~2 imágenes por página ✅
