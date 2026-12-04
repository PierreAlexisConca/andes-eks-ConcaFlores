# Load Testing para Andes Market

Este directorio contiene los scripts de prueba de carga para validar el HPA (Horizontal Pod Autoscaler) de la API.

## Requisitos

- **k6**: Herramienta de prueba de carga
  - Instalación: https://k6.io/docs/getting-started/installation/
  - Windows: `winget install k6` o descarga desde https://k6.io/
  - macOS: `brew install k6`
  - Linux: Ver documentación oficial

- **kubectl**: Configurado y conectado al clúster EKS

## Archivos

- `k6-load-test.js`: Script de prueba con k6
- `run-load-test.sh`: Script bash para ejecutar la prueba (Linux/macOS)
- `run-load-test.ps1`: Script PowerShell para ejecutar la prueba (Windows)

## Cómo ejecutar

### En Windows (PowerShell)

```powershell
cd load-test
.\run-load-test.ps1
```

### En Linux/macOS

```bash
cd load-test
chmod +x run-load-test.sh
./run-load-test.sh
```

### Manual con k6

```bash
# Obtener la URL del ALB
export ALB_URL=$(kubectl get ingress andes-ingress -n andes-prod -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

# Ejecutar la prueba
export API_URL="http://$ALB_URL"
k6 run k6-load-test.js
```

## Perfil de carga

La prueba sigue este perfil:

1. **0-30s**: Ramp up a 10 usuarios
2. **30s-1m30s**: Ramp up a 50 usuarios
3. **1m30s-3m30s**: Mantener 50 usuarios (2 minutos)
4. **3m30s-4m**: Spike a 100 usuarios
5. **4m-5m**: Mantener 100 usuarios
6. **5m-5m30s**: Ramp down a 0

**Duración total**: ~5.5 minutos

## Monitorear el HPA

En otra terminal, ejecuta:

```bash
kubectl get hpa api-hpa -n andes-prod -w
```

Deberías ver:

- Inicialmente: 2 réplicas
- Durante la carga: Escalar hasta 6 réplicas (máximo)
- Después de la carga: Volver a 2 réplicas (tarda ~5 minutos)

## Monitorear los pods

```bash
kubectl get pods -n andes-prod -l app=api -w
```

## Métricas esperadas

- **P95 response time**: < 500ms
- **Error rate**: < 10%
- **Successful requests**: > 90%

## Resultados

Los resultados se guardan en `load-test-results.json` con métricas detalladas.

## Troubleshooting

### "k6 is not installed"

Instala k6 siguiendo la documentación oficial.

### "Could not get ALB URL"

Verifica que el Ingress esté desplegado y el ALB provisionado:

```bash
kubectl get ingress -n andes-prod
```

### HPA no escala

Verifica que metrics-server esté instalado:

```bash
kubectl get deployment metrics-server -n kube-system
```

Verifica que el Deployment tenga resource requests definidos:

```bash
kubectl describe deployment api -n andes-prod
```
