# 🏠 Testing Local con Minikube/Kind

## ⚠️ Importante: Solo para Práctica

**Para la ENTREGA debes usar AWS EKS** según el PDF del profesor. Esto es solo para:
- ✅ Practicar sin gastar dinero
- ✅ Verificar que tus manifiestos funcionan
- ✅ Familiarizarte con kubectl y Kubernetes
- ❌ NO vale para la entrega del proyecto

---

## 🔧 Instalación de Minikube (Windows)

### Opción 1: Con winget (Recomendado)
```powershell
# Instalar minikube
winget install Kubernetes.minikube

# Instalar kubectl
winget install Kubernetes.kubectl
```

### Opción 2: Manual
1. Descargar desde: https://minikube.sigs.k8s.io/docs/start/
2. Agregar al PATH

### Verificar instalación
```powershell
minikube version
kubectl version --client
```

---

## 🚀 Iniciar Cluster Local

```powershell
# Iniciar minikube (usa Docker Desktop si lo tienes)
minikube start --cpus=4 --memory=8192 --driver=docker

# O si no tienes Docker:
minikube start --cpus=4 --memory=8192 --driver=hyperv

# Verificar
kubectl get nodes
```

---

## 📦 Desplegar Aplicación Localmente

### 1. Construir Imágenes Localmente

```powershell
# Configurar Docker para usar el daemon de minikube
& minikube -p minikube docker-env --shell powershell | Invoke-Expression

# Construir API
cd apps\api
docker build -t andes-api:local .

# Construir Frontend
cd ..\frontend
docker build -t andes-frontend:local .

cd ..\..
```

### 2. Crear Namespace
```powershell
kubectl create namespace andes-local
```

### 3. Desplegar Base de Datos

```powershell
# Crear Secret
kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: db-credentials
  namespace: andes-local
type: Opaque
stringData:
  POSTGRES_DB: andesmarket
  POSTGRES_USER: andesadmin
  POSTGRES_PASSWORD: local123
  DB_HOST: postgres-service
  DB_PORT: "5432"
  DB_NAME: andesmarket
  DB_USER: andesadmin
  DB_PASSWORD: local123
EOF

# Desplegar PostgreSQL (sin PVC para simplificar)
kubectl apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: postgres-service
  namespace: andes-local
spec:
  type: ClusterIP
  clusterIP: None
  ports:
    - port: 5432
      targetPort: 5432
  selector:
    app: postgres
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: postgres
  namespace: andes-local
spec:
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
      - name: postgres
        image: postgres:16-alpine
        ports:
        - containerPort: 5432
        env:
        - name: POSTGRES_DB
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: POSTGRES_DB
        - name: POSTGRES_USER
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: POSTGRES_USER
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: POSTGRES_PASSWORD
        resources:
          requests:
            memory: "128Mi"
            cpu: "100m"
          limits:
            memory: "256Mi"
            cpu: "200m"
EOF
```

### 4. Desplegar API

```powershell
kubectl apply -f - <<EOF
apiVersion: v1
kind: ConfigMap
metadata:
  name: api-config
  namespace: andes-local
data:
  NODE_ENV: "development"
  PORT: "3000"
---
apiVersion: v1
kind: Service
metadata:
  name: api-service
  namespace: andes-local
spec:
  type: ClusterIP
  ports:
    - port: 3000
      targetPort: 3000
  selector:
    app: api
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: andes-local
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: api
        image: andes-api:local
        imagePullPolicy: Never  # Usar imagen local
        ports:
        - containerPort: 3000
        env:
        - name: NODE_ENV
          valueFrom:
            configMapKeyRef:
              name: api-config
              key: NODE_ENV
        - name: PORT
          valueFrom:
            configMapKeyRef:
              name: api-config
              key: PORT
        - name: APP_VERSION
          value: "1.0.0-local"
        - name: DB_HOST
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: DB_HOST
        - name: DB_PORT
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: DB_PORT
        - name: DB_NAME
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: DB_NAME
        - name: DB_USER
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: DB_USER
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: DB_PASSWORD
        resources:
          requests:
            memory: "64Mi"
            cpu: "50m"
          limits:
            memory: "128Mi"
            cpu: "100m"
        livenessProbe:
          httpGet:
            path: /api/health
            port: 3000
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /api/ready
            port: 3000
          initialDelaySeconds: 10
          periodSeconds: 5
EOF
```

### 5. Desplegar Frontend

```powershell
kubectl apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: frontend-service
  namespace: andes-local
spec:
  type: ClusterIP
  ports:
    - port: 8080
      targetPort: 8080
  selector:
    app: frontend
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
  namespace: andes-local
spec:
  replicas: 2
  selector:
    matchLabels:
      app: frontend
  template:
    metadata:
      labels:
        app: frontend
    spec:
      containers:
      - name: frontend
        image: andes-frontend:local
        imagePullPolicy: Never  # Usar imagen local
        ports:
        - containerPort: 8080
        resources:
          requests:
            memory: "32Mi"
            cpu: "25m"
          limits:
            memory: "64Mi"
            cpu: "50m"
        livenessProbe:
          httpGet:
            path: /health
            port: 8080
          initialDelaySeconds: 10
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /health
            port: 8080
          initialDelaySeconds: 5
          periodSeconds: 5
EOF
```

### 6. Crear Ingress Local

```powershell
# Habilitar ingress addon en minikube
minikube addons enable ingress

# Esperar a que el controller esté listo
kubectl wait --namespace ingress-nginx `
  --for=condition=ready pod `
  --selector=app.kubernetes.io/component=controller `
  --timeout=120s

# Crear Ingress
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: andes-ingress
  namespace: andes-local
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
  - host: andes.local
    http:
      paths:
      - path: /api
        pathType: Prefix
        backend:
          service:
            name: api-service
            port:
              number: 3000
      - path: /
        pathType: Prefix
        backend:
          service:
            name: frontend-service
            port:
              number: 8080
EOF
```

### 7. Acceder a la Aplicación

```powershell
# Opción A: Port-forward (más fácil)
kubectl port-forward -n andes-local svc/frontend-service 8080:8080

# Ahora abre en el navegador:
# http://localhost:8080

# En otra terminal para la API:
kubectl port-forward -n andes-local svc/api-service 3000:3000
```

**O Opción B: Usar minikube tunnel**
```powershell
# En una terminal administrativa:
minikube tunnel

# Agregar a C:\Windows\System32\drivers\etc\hosts:
# 127.0.0.1 andes.local

# Abrir en navegador:
# http://andes.local
```

---

## 🧪 Probar HPA Localmente

### 1. Instalar metrics-server

```powershell
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# Parchear para minikube (necesario)
kubectl patch deployment metrics-server -n kube-system --type='json' -p='[
  {
    "op": "add",
    "path": "/spec/template/spec/containers/0/args/-",
    "value": "--kubelet-insecure-tls"
  }
]'
```

### 2. Crear HPA

```powershell
kubectl apply -f - <<EOF
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: api-hpa
  namespace: andes-local
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: api
  minReplicas: 2
  maxReplicas: 4  # Menos que en AWS por recursos limitados
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 50  # Más bajo para que escale más fácil
EOF
```

### 3. Generar Carga

```powershell
# Instalar hey (herramienta de carga ligera)
# Windows: descargar de https://github.com/rakyll/hey/releases

# O usar curl en loop:
while ($true) {
  curl http://localhost:3000/api/products
  Start-Sleep -Milliseconds 100
}

# Monitorear HPA:
kubectl get hpa -n andes-local -w
```

---

## 📊 Comandos Útiles

```powershell
# Ver todo
kubectl get all -n andes-local

# Ver logs
kubectl logs -f deployment/api -n andes-local
kubectl logs -f deployment/frontend -n andes-local

# Métricas (después de instalar metrics-server)
kubectl top nodes
kubectl top pods -n andes-local

# Acceder a la BD
kubectl exec -it -n andes-local deployment/postgres -- psql -U andesadmin -d andesmarket

# Ver HPA
kubectl get hpa -n andes-local

# Describir pods
kubectl describe pod -n andes-local <pod-name>
```

---

## 🧹 Limpiar Todo

```powershell
# Eliminar namespace (elimina todo dentro)
kubectl delete namespace andes-local

# O detener minikube completamente
minikube stop
minikube delete
```

---

## ⚠️ Limitaciones del Entorno Local

**Lo que SÍ puedes probar:**
- ✅ Deployments, Services, ConfigMaps, Secrets
- ✅ StatefulSets (sin PVC persistente real)
- ✅ HPA (con metrics-server)
- ✅ Ingress (con nginx-ingress)
- ✅ Probes y health checks
- ✅ Resource limits
- ✅ Logs y debugging

**Lo que NO es igual que AWS:**
- ❌ ALB (usarás nginx-ingress)
- ❌ EBS volumes (no hay almacenamiento persistente real)
- ❌ ECR (usas imágenes locales)
- ❌ IAM/IRSA (no hay autenticación AWS)
- ❌ NAT Gateway, VPC (es un solo nodo)
- ❌ Multi-AZ (no hay alta disponibilidad real)

---

## 🎯 Workflow Recomendado

### Semana 1-2: Práctica Local (GRATIS)
1. ✅ Instalar minikube
2. ✅ Desplegar aplicación localmente
3. ✅ Probar todos los manifiestos
4. ✅ Familiarizarte con kubectl
5. ✅ Hacer ajustes sin gastar dinero

### Semana 3: Despliegue en AWS (USA CRÉDITOS)
1. ✅ Verificar saldo de créditos AWS
2. ✅ Desplegar con Terraform
3. ✅ Tomar TODAS las capturas de pantalla
4. ✅ Grabar el video
5. ✅ **DESTRUIR TODO inmediatamente**

---

## 💡 Comparación: Local vs AWS

| Aspecto | Local (Minikube) | AWS EKS |
|---------|------------------|---------|
| **Costo** | GRATIS | ~$5/día |
| **Tiempo setup** | 5 min | 20 min |
| **Realismo** | 60% | 100% |
| **Para practicar** | ✅ Perfecto | ❌ Caro |
| **Para entregar** | ❌ No válido | ✅ Requerido |
| **Persistencia** | Limitada | Real |
| **Networking** | Simulado | Real (VPC, ALB) |
| **IAM/Seguridad** | No | Sí |

---

## 🎓 Recomendación Final

1. **Practica TODO en local primero** (1-2 semanas)
   - Domina kubectl
   - Prueba tus manifiestos
   - Familiarízate con Kubernetes
   - **Costo: $0**

2. **Despliega en AWS solo cuando estés listo** (1 día)
   - Haz el `terraform apply`
   - Toma TODAS las capturas
   - Graba el video completo
   - Haz el `terraform destroy` inmediatamente
   - **Costo: ~$5**

**No dejes el cluster en AWS activo más de 1 día!**

---

## 📚 Recursos para Aprender

- [Minikube Docs](https://minikube.sigs.k8s.io/docs/)
- [Kubernetes Tutorial](https://kubernetes.io/docs/tutorials/kubernetes-basics/)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)

---

**¡Practica local primero, despliega en AWS después!** 🚀
