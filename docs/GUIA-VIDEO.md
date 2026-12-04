# Guía para el Video de Demostración

Duración: **5 a 8 minutos**  
Formato: **YouTube (no listado) o Google Drive**

## 🎬 Preparación

### Antes de grabar:

1. **Tener el clúster funcionando** con todo desplegado
2. **Obtener la URL del ALB** y verificar que funciona
3. **Limpiar tu escritorio** (opcional, pero profesional)
4. **Cerrar pestañas innecesarias** del navegador
5. **Preparar las ventanas**:
   - Terminal con kubectl
   - Navegador con la aplicación
   - AWS Console (opcional)

### Software de grabación:

- **Windows**: OBS Studio, Xbox Game Bar
- **macOS**: QuickTime Player, OBS Studio
- **Linux**: OBS Studio, SimpleScreenRecorder

### Configuración de grabación:

- **Resolución**: 1920x1080 (Full HD) recomendado
- **FPS**: 30
- **Audio**: Grabar tu voz explicando (obligatorio)

---

## 📝 Guion del Video

### Introducción (30 segundos)

**[Pantalla: Tu rostro o presentación]**

> "Hola, soy [Tu Nombre], estudiante de [Tu Código]. En este video voy a demostrar el despliegue de Andes Market, una aplicación de 3 capas en Amazon EKS con infraestructura como código, escalado automático y CI/CD."

---

### Parte 1: Recorrido de la Aplicación (1.5 minutos)

**[Pantalla: Navegador con la aplicación]**

> "Primero, voy a mostrar la aplicación funcionando. Esta es la interfaz de Andes Market, desplegada en un Application Load Balancer de AWS."

**Acciones**:
1. Mostrar la URL del ALB en la barra de direcciones
2. Mostrar el estado de la API (Online)
3. **Crear un producto**:
   - Nombre: "Laptop HP Pavilion"
   - Descripción: "Laptop gaming con RTX 4060"
   - Precio: 3500
   - Clic en "Agregar Producto"
4. Ver el mensaje de éxito
5. **Crear 2-3 productos más** rápidamente
6. Mostrar la lista de productos actualizada

> "Como pueden ver, la aplicación está funcionando correctamente. Los datos se están guardando en PostgreSQL, que corre en un StatefulSet dentro del clúster."

---

### Parte 2: Arquitectura del Clúster (1 minuto)

**[Pantalla: Terminal + AWS Console]**

> "Ahora voy a mostrar la infraestructura que soporta esta aplicación."

**Terminal**:
```bash
# Mostrar nodos
kubectl get nodes -o wide

# Mostrar todos los recursos
kubectl get all -n andes-prod

# Mostrar el Ingress
kubectl get ingress -n andes-prod

# Mostrar el HPA
kubectl get hpa -n andes-prod
```

**Narración mientras ejecutas**:
> "Tenemos 2 nodos EC2 en el clúster EKS. En el namespace 'andes-prod' corren nuestros pods: 2 réplicas del frontend con Nginx, 2 réplicas de la API con Node.js, y 1 réplica de PostgreSQL. El Application Load Balancer está gestionado por el AWS Load Balancer Controller, y el HPA está configurado para escalar la API entre 2 y 6 pods basándose en el uso de CPU."

**[Pantalla: AWS Console - opcional]**
- Mostrar EKS Cluster
- Mostrar ALB en EC2 > Load Balancers

---

### Parte 3: Prueba del HPA (3 minutos)

**[Pantalla: 2 terminales lado a lado]**

**Terminal 1 (izquierda)**: Monitoreo del HPA
```bash
kubectl get hpa api-hpa -n andes-prod -w
```

**Terminal 2 (derecha)**: Ejecutar prueba de carga
```bash
cd load-test
.\run-load-test.ps1  # o ./run-load-test.sh
```

**Narración**:
> "Voy a demostrar el escalado automático ejecutando una prueba de carga con k6. En la terminal izquierda estoy monitoreando el HPA en tiempo real."

**Durante la prueba (ir narrando lo que ves)**:
> "La prueba está generando tráfico... Como pueden ver, el uso de CPU está aumentando... El HPA ha detectado que superamos el 60% objetivo... Ahora está creando nuevos pods... Pasamos de 2 a 4 réplicas... ahora 5... llegando al máximo de 6 réplicas."

**Mostrar pods escalando**:
```bash
# En otra terminal o alternar
kubectl get pods -n andes-prod -l app=api
```

**Al finalizar la prueba**:
> "La prueba ha terminado. Como pueden ver en el resumen de k6, [mencionar métricas clave: requests totales, success rate, p95]. Ahora vamos a esperar unos segundos para ver el HPA escalar hacia abajo..."

**[Esperar 1-2 minutos]**

> "El HPA está reduciendo las réplicas gradualmente... volviendo a 4... luego a 3... y eventualmente volverá a 2 réplicas que es el mínimo configurado."

---

### Parte 4: CI/CD Pipeline (1.5 minutos)

**[Pantalla: GitHub]**

> "Ahora voy a mostrar el pipeline de CI/CD configurado con GitHub Actions."

**Acciones**:
1. Ir a tu repositorio en GitHub
2. Ir a la pestaña "Actions"
3. Mostrar un workflow exitoso (verde)
4. Abrir el workflow y mostrar los steps:
   - Build API image
   - Build Frontend image
   - Push to ECR
   - Deploy to EKS

**Narración**:
> "El pipeline está configurado con OIDC para autenticación sin llaves estáticas. Cada vez que hago push a la rama main, automáticamente construye las imágenes Docker, las sube a ECR con versionado automático, y actualiza los deployments en Kubernetes."

**[Opcional: Mostrar ECR con imágenes]**
- AWS Console > ECR
- Mostrar los 2 repositorios con múltiples versiones

---

### Parte 5: Resumen y Consideraciones (1 minuto)

**[Pantalla: Tu rostro o presentación final]**

> "Para resumir, en este proyecto he desplegado una aplicación completa de 3 capas en Amazon EKS utilizando:"

- **Infraestructura como Código** con Terraform
- **Alta disponibilidad** con múltiples réplicas y subredes
- **Escalado automático** con HPA basado en CPU
- **Rolling updates** sin downtime
- **CI/CD automatizado** con GitHub Actions y OIDC
- **Seguridad**: pods no-root, subredes privadas, IAM con mínimo privilegio

> "La arquitectura sigue las mejores prácticas de AWS y Kubernetes, con un costo estimado de [tu cálculo] por mes si se mantiene activo 24/7, pero que se reduce significativamente al destruir la infraestructura después de cada sesión de trabajo."

> "Todos los recursos han sido etiquetados correctamente, el código está versionado en GitHub, y la documentación completa está en el README del repositorio."

**[Mostrar rápidamente el README.md]**

> "Gracias por ver este video. Toda la infraestructura será destruida después de la entrega para evitar cargos innecesarios."

---

## ✅ Checklist de Grabación

### Antes de grabar:
- [ ] Clúster funcionando
- [ ] ALB accesible
- [ ] Aplicación probada
- [ ] k6 instalado
- [ ] Terminal limpia
- [ ] Navegador limpio (cerrar pestañas personales)
- [ ] Audio configurado y probado

### Durante la grabación:
- [ ] Hablar claro y pausado
- [ ] Explicar QUÉ estás haciendo y POR QUÉ
- [ ] No quedarse en silencio
- [ ] Zoom en partes importantes si es necesario
- [ ] Mantener el cursor visible

### Después de grabar:
- [ ] Revisar el video completo
- [ ] Verificar que el audio se escucha bien
- [ ] Verificar que todo lo importante es visible
- [ ] Editar si es necesario (cortar pausas largas, errores)
- [ ] Exportar en buena calidad
- [ ] Subir a YouTube (no listado) o Google Drive
- [ ] Verificar que el enlace funciona
- [ ] Agregar el enlace al README.md

---

## 🎥 Tips para Mejorar el Video

### Audio:
- Usa audífonos con micrófono
- Graba en un lugar silencioso
- Habla como si le explicaras a un compañero
- No murmures ni hables demasiado rápido

### Visual:
- Usa zoom para texto pequeño
- Resalta el cursor o usa herramientas de highlight
- No cambies de ventana muy rápido
- Deja 1-2 segundos después de cada acción para que se vea

### Narración:
- Explica el "por qué", no solo el "qué"
- Anticipa lo que va a pasar: "Ahora voy a..."
- Comenta los resultados: "Como pueden ver..."
- Si algo no sale perfecto, explícalo (es normal)

### Duración:
- **5 minutos mínimo**: No te apures demasiado
- **8 minutos máximo**: No te extiendas innecesariamente
- Practica antes si es necesario

---

## 📤 Publicación

### YouTube (Recomendado):
1. Subir como "No listado" (no público)
2. Título: "S09 AP7 - Andes Market EKS - [Tu Nombre]"
3. Descripción: Breve descripción del proyecto
4. Copiar el enlace

### Google Drive:
1. Subir el video
2. Configurar permisos: "Cualquiera con el enlace puede ver"
3. Copiar el enlace

### En el README:
Agregar al final del README.md:
```markdown
## 📹 Video de Demostración

[Ver video de demostración](https://youtube.com/...)

Duración: X minutos
```

---

## ⏱️ Timing Sugerido

| Sección | Tiempo | Acumulado |
|---------|--------|-----------|
| Introducción | 30s | 0:30 |
| Aplicación funcionando | 1:30 | 2:00 |
| Arquitectura del clúster | 1:00 | 3:00 |
| Prueba HPA en vivo | 3:00 | 6:00 |
| CI/CD Pipeline | 1:30 | 7:30 |
| Resumen y cierre | 1:00 | 8:30 |

**Duración ideal**: 6-7 minutos  
**Con buffer**: hasta 8 minutos

---

## 🚨 Errores Comunes a Evitar

- ❌ No explicar lo que estás haciendo
- ❌ Ir demasiado rápido
- ❌ Audio inaudible o con ruido
- ❌ Texto demasiado pequeño
- ❌ No mostrar resultados de la prueba de carga
- ❌ Olvidar mencionar aspectos técnicos importantes
- ❌ Video más largo de 8 minutos
- ❌ Olvidar subir el enlace al README

---

¡Buena suerte con tu grabación! 🎬
