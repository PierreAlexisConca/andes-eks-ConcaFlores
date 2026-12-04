# ✅ Checklist de Entrega Final - S09 AP7

## 📋 Lo que el Profesor Pide

Según las instrucciones, debes entregar:

1. ✅ **Código de infraestructura** (Terraform)
2. ✅ **Manifiestos de Kubernetes** 
3. ✅ **Pipeline CI/CD** (GitHub Actions)
4. ✅ **Informe PDF** en carpeta `docs/` con:
   - Evidencias de las 9 fases
   - Respuestas a 6 preguntas de comprensión
5. ✅ **Video de 5-8 minutos** enlazado desde README

---

## 📂 Estructura de tu Entrega

```
andes-eks-ConcaFlores/
├── ✅ infra/                          # 1. Código de infraestructura (Terraform)
│   ├── vpc.tf
│   ├── eks.tf
│   ├── ecr.tf
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
│
├── ✅ k8s/                            # 2. Manifiestos de Kubernetes
│   ├── namespace.yaml
│   ├── db-secret.yaml
│   ├── db-storageclass.yaml
│   ├── db-statefulset.yaml
│   ├── api-configmap.yaml
│   ├── api-deployment.yaml
│   ├── api-hpa.yaml
│   ├── frontend-deployment.yaml
│   └── ingress.yaml
│
├── ✅ .github/workflows/             # 3. Pipeline CI/CD
│   └── deploy.yaml
│
├── ✅ docs/                           # 4. Informe PDF
│   ├── INFORME-ESTRUCTURA.md        ← Guía para crear tu PDF
│   ├── [TU-INFORME].pdf             ← CREAR ESTE ARCHIVO
│   └── capturas/                     ← Carpeta para screenshots (crear)
│
├── ✅ README.md                       # 5. Con link al video
│
└── apps/                              # Código de la aplicación
    ├── api/
    └── frontend/
```

---

## 🎯 Pasos para Completar la Entrega

### Paso 1: Crear el Informe PDF (docs/)

**Archivo a crear**: `docs/Informe-S09-AP7-ConcaFlores.pdf`

#### 1.1. Leer la Guía
```powershell
# Abrir la estructura del informe
code docs/INFORME-ESTRUCTURA.md
```

Este archivo te dice **EXACTAMENTE** qué capturas tomar y qué escribir.

#### 1.2. Tomar Capturas de Pantalla

**Capturas de código** (VS Code):
1. Abrir archivo `infra/vpc.tf` → Screenshot
2. Abrir archivo `infra/eks.tf` → Screenshot
3. Abrir archivo `infra/ecr.tf` → Screenshot
4. Abrir archivo `k8s/db-statefulset.yaml` → Screenshot
5. Abrir archivo `k8s/api-deployment.yaml` → Screenshot
6. Abrir archivo `k8s/api-hpa.yaml` → Screenshot
7. Abrir archivo `k8s/ingress.yaml` → Screenshot
8. Abrir archivo `.github/workflows/deploy.yaml` → Screenshot

**Capturas de terminal**:
```powershell
# 9. Terraform plan
cd infra
terraform plan | Out-File -FilePath plan-output.txt
# Screenshot del output

# 10. Docker compose services
cd ..
docker compose ps
# Screenshot

# 11. Ver datos en PostgreSQL
docker exec andes-postgres psql -U andesadmin -d andesmarket -c "SELECT * FROM products;"
# Screenshot

# 12. API funcionando
Invoke-RestMethod http://localhost:3000/api/products | ConvertTo-Json
# Screenshot

# 13. Ver logs
docker compose logs api --tail 50
# Screenshot
```

**Capturas de navegador**:
14. Ir a `http://localhost` → Screenshot de la interfaz
15. Crear un producto → Screenshot
16. Ver lista de productos → Screenshot
17. Ir a `http://localhost:3000/api/products` → Screenshot del JSON
18. Ir a `http://localhost:3000/api/health` → Screenshot

**Diagrama de arquitectura**:
19. Crear diagrama en draw.io, Lucidchart o Excalidraw
    - Usar como referencia el diagrama del README
    - Debe mostrar: VPC, subnets, EKS, ALB, nodos, pods

#### 1.3. Crear Carpeta de Capturas
```powershell
# Crear carpeta para organizar
New-Item -ItemType Directory -Path docs/capturas -Force

# Mover todas tus capturas ahí
# Renombrarlas: 
# - fase1-vpc-code.png
# - fase2-eks-code.png
# - fase5-app-funcionando.png
# etc.
```

#### 1.4. Escribir el Informe

**Opción A: Microsoft Word**
1. Abrir Word
2. Crear documento siguiendo `docs/INFORME-ESTRUCTURA.md`
3. Insertar capturas desde `docs/capturas/`
4. Máximo 12 páginas
5. Guardar como PDF: `Informe-S09-AP7-ConcaFlores.pdf`

**Opción B: Google Docs**
1. Ir a docs.google.com
2. Crear documento nuevo
3. Seguir estructura de `INFORME-ESTRUCTURA.md`
4. Insertar capturas
5. Descargar como PDF

**Opción C: LaTeX (Avanzado)**
1. Usar Overleaf
2. Template: article
3. Insertar capturas con `\includegraphics`
4. Compilar a PDF

#### 1.5. Mover PDF a docs/
```powershell
# Mover tu PDF a la carpeta docs/
Move-Item "Informe-S09-AP7-ConcaFlores.pdf" -Destination "docs/"
```

---

### Paso 2: Grabar y Subir el Video

#### 2.1. Leer las Guías
```powershell
# Script del video
code docs/GUIA-VIDEO.md

# Instrucciones de grabación y subida
code docs/COMO-SUBIR-VIDEO.md
```

#### 2.2. Preparar el Ambiente
```powershell
# Asegurarte que todo esté corriendo
docker compose up -d

# Verificar
docker compose ps

# Abrir navegador en localhost
start http://localhost
```

#### 2.3. Grabar el Video

**Usar**: OBS Studio, Loom, PowerPoint o Zoom

**Duración**: 5-8 minutos

**Contenido mínimo**:
1. Presentación (30 seg)
2. Mostrar código (2 min): infra/, k8s/, .github/workflows/
3. Demo funcionando (3 min): crear productos, listar, verificar BD
4. Arquitectura (1 min): explicar diagrama
5. Conclusión (30 seg)

#### 2.4. Subir a Google Drive

1. Ir a: https://drive.google.com
2. Subir video MP4
3. Clic derecho → Compartir
4. **"Cualquiera con el enlace" puede ver**
5. Copiar link

#### 2.5. Actualizar README

```powershell
# Abrir README
code README.md

# Buscar línea 440 aproximadamente:
# **🎬 [VER VIDEO AQUÍ](https://drive.google.com/AQUI_VA_TU_LINK)**

# Reemplazar con tu link real
```

Ejemplo:
```markdown
**🎬 [VER VIDEO AQUÍ](https://drive.google.com/file/d/1xK3pQr8tY2mNvL9hW6zJ5aF4bC1dE0fG/view)**
```

---

### Paso 3: Verificar que Tienes Todo

#### Checklist de Archivos

```powershell
# Verificar estructura
tree /F
```

Debes tener:
- ✅ `infra/` con archivos .tf
- ✅ `k8s/` con archivos .yaml
- ✅ `.github/workflows/deploy.yaml`
- ✅ `docs/Informe-S09-AP7-ConcaFlores.pdf` ← **IMPORTANTE**
- ✅ `README.md` con link al video actualizado
- ✅ Video subido a Drive con permisos públicos

#### Verificar Link del Video

```powershell
# Copiar link del README
# Pegarlo en navegador modo incógnito (Ctrl+Shift+N)
# Debe abrirse SIN pedir login
```

---

### Paso 4: Subir Todo a GitHub

```powershell
# Ver qué archivos nuevos hay
git status

# Agregar todo
git add .

# Commit
git commit -m "feat: entrega final S09 AP7 - informe PDF y video"

# Push
git push origin main
```

---

## 📦 Formato de Entrega

### Opción A: Repositorio GitHub (Recomendado)

Entregar el **link del repositorio**:
```
https://github.com/tuusuario/andes-eks-ConcaFlores
```

El profesor debe poder:
1. Ver el código (infra/, k8s/, .github/)
2. Descargar el PDF desde `docs/`
3. Ver el video desde el link en README

### Opción B: ZIP (Alternativa)

Si el profesor pide ZIP:

```powershell
# Crear ZIP del proyecto
Compress-Archive -Path . -DestinationPath "../andes-eks-ConcaFlores-entrega.zip" -Force

# EXCLUIR carpetas innecesarias
# .git, .terraform, node_modules
```

Contenido del ZIP debe incluir:
- ✅ Carpeta `infra/` completa
- ✅ Carpeta `k8s/` completa
- ✅ Carpeta `.github/workflows/` completa
- ✅ Carpeta `docs/` con el PDF
- ✅ README.md con link al video
- ✅ docker-compose.yml
- ✅ Carpetas `apps/` con código fuente

---

## 🎯 Criterios de Evaluación (Estimados)

Según las rúbricas típicas de Kubernetes/DevOps:

| Criterio | Puntos | ¿Lo tienes? |
|----------|--------|-------------|
| **Código de Infraestructura (Terraform)** | 20% | ✅ Sí |
| **Manifiestos K8s correctos** | 20% | ✅ Sí |
| **Pipeline CI/CD funcional** | 15% | ✅ Sí |
| **Informe PDF completo** | 25% | ⏳ Por hacer |
| **Video demostración** | 15% | ⏳ Por hacer |
| **Respuestas preguntas técnicas** | 5% | ✅ En el informe |

---

## ⚠️ Errores Comunes a Evitar

1. ❌ **No incluir el PDF en docs/**
   - ✅ Crear `docs/Informe-S09-AP7-ConcaFlores.pdf`

2. ❌ **Link del video privado**
   - ✅ Configurar "Cualquiera con el enlace"

3. ❌ **Video muy largo (>10 min)**
   - ✅ Mantener entre 5-8 minutos

4. ❌ **Capturas de pantalla ilegibles**
   - ✅ Texto debe ser visible (zoom si es necesario)

5. ❌ **Olvidar subir cambios a GitHub**
   - ✅ Hacer `git push` después de todo

6. ❌ **No explicar que es local vs AWS**
   - ✅ En el informe, incluir la nota sobre pruebas locales

---

## 📧 ¿Qué Enviar al Profesor?

### Email de Entrega

**Asunto**: 
```
S09 AP7 - Andes Market EKS - [Tu Nombre Completo]
```

**Cuerpo del email**:
```
Estimado profesor,

Adjunto mi entrega de la práctica calificada S09 AP7 - Despliegue en AWS EKS.

Repositorio GitHub: https://github.com/tuusuario/andes-eks-ConcaFlores

Contenido:
✅ Código de infraestructura (Terraform): /infra
✅ Manifiestos de Kubernetes: /k8s  
✅ Pipeline CI/CD: /.github/workflows/deploy.yaml
✅ Informe PDF: /docs/Informe-S09-AP7-ConcaFlores.pdf
✅ Video de demostración: Enlazado desde README.md

Nota: Debido a limitaciones de créditos AWS Educate, el proyecto se desarrolló 
y probó localmente con Docker Compose. Todo el código de infraestructura está 
listo para deployment en AWS EKS real.

Saludos,
[Tu Nombre]
[Tu Código de Estudiante]
```

---

## ✨ Resumen Ejecutivo

### Lo que YA TIENES ✅
1. Código Terraform completo en `infra/`
2. Manifiestos Kubernetes en `k8s/`
3. Pipeline GitHub Actions en `.github/workflows/`
4. Aplicación funcionando localmente
5. README con instrucciones completas
6. Guías de evidencias en `docs/`

### Lo que FALTA HACER ⏳
1. **Crear el PDF** siguiendo `docs/INFORME-ESTRUCTURA.md`
   - Tomar ~20 capturas de pantalla
   - Escribir 10-12 páginas
   - Incluir diagrama de arquitectura
   - Responder 6 preguntas de comprensión

2. **Grabar el video** siguiendo `docs/GUIA-VIDEO.md`
   - 5-8 minutos
   - Mostrar código + demo funcionando
   - Subir a Google Drive
   - Actualizar link en README

3. **Push final a GitHub**
   - `git add .`
   - `git commit -m "feat: entrega final"`
   - `git push origin main`

---

## ⏱️ Estimación de Tiempo

- 📄 Crear PDF: **2-3 horas**
  - Capturas: 30 min
  - Escribir: 1.5-2 horas
  - Formatear: 30 min

- 🎥 Grabar video: **1 hora**
  - Preparar: 15 min
  - Grabar (con intentos): 30 min
  - Subir y configurar: 15 min

- ✅ Verificación final: **15 min**

**Total**: ~3-4 horas de trabajo concentrado

---

## 🚀 ¡Ahora Sí, a Trabajar!

Prioridad de tareas:

1. **AHORA**: Crear carpeta de capturas y empezar a tomar screenshots
2. **HOY**: Terminar el informe PDF
3. **MAÑANA**: Grabar y subir el video
4. **FINAL**: Push a GitHub y enviar al profesor

¡Tienes todo lo necesario para sacar una excelente nota! 💪

---

## 📞 Ayuda Rápida

Si tienes dudas:
1. Leer: `docs/INFORME-ESTRUCTURA.md` (guía del PDF)
2. Leer: `docs/GUIA-VIDEO.md` (script del video)
3. Leer: `docs/COMO-SUBIR-VIDEO.md` (subir a Drive)
4. Revisar: Ejemplos de capturas en este mismo archivo

¡Éxito con la entrega! 🎓
