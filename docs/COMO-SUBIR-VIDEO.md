# Cómo Subir y Enlazar el Video

## 📹 Paso 1: Grabar el Video

Usa cualquiera de estas opciones:

### Opción A: OBS Studio (Recomendado - Profesional)
1. Descargar: https://obsproject.com/
2. Configurar:
   - Sources → Display Capture (tu pantalla)
   - Sources → Audio Input Capture (micrófono)
3. Grabar con `Start Recording`
4. Formato de salida: MP4 (1920x1080, 30fps)

### Opción B: PowerPoint
1. Abrir PowerPoint
2. `Insertar` → `Grabación de pantalla`
3. Seleccionar área y grabar
4. Exportar como video MP4

### Opción C: Loom (Más Fácil)
1. Instalar extensión: https://www.loom.com/
2. Clic en botón de Loom
3. Seleccionar "Screen + Camera"
4. Grabar (máx 5 min gratis)
5. Descargar el video

### Opción D: Zoom
1. Abrir Zoom
2. Nueva reunión (solo tú)
3. `Compartir pantalla`
4. Clic en `Grabar` (en local)
5. Finalizar → Zoom convierte a MP4

---

## ☁️ Paso 2: Subir a Google Drive

### 2.1. Acceder a Drive
1. Ir a: https://drive.google.com
2. Iniciar sesión con tu cuenta institucional o personal

### 2.2. Crear Carpeta (Opcional)
1. Clic en `+ Nuevo` → `Nueva carpeta`
2. Nombre: `Kubernetes-S09-AP7`

### 2.3. Subir Video
1. Arrastrar el archivo MP4 a la carpeta
2. O: `+ Nuevo` → `Subir archivo`
3. Esperar a que termine (puede tardar según tamaño)

### 2.4. Configurar Permisos
1. Clic derecho en el video → `Compartir`
2. En la parte superior: `Cambiar a cualquiera con el enlace`
3. Permisos: `Lector` (pueden ver pero no editar)
4. Copiar el enlace generado

---

## 🔗 Paso 3: Obtener Link Correcto

Google Drive genera un link como:
```
https://drive.google.com/file/d/1ABCxyz123-ESTE_ES_EL_ID/view?usp=sharing
```

**Dos formatos que puedes usar**:

### Formato 1: Link Directo (Recomendado)
```
https://drive.google.com/file/d/1ABCxyz123-ESTE_ES_EL_ID/view
```

### Formato 2: Preview Embebido
```
https://drive.google.com/file/d/1ABCxyz123-ESTE_ES_EL_ID/preview
```

---

## ✏️ Paso 4: Actualizar README

1. Abrir `README.md` en VS Code
2. Buscar la línea:
   ```markdown
   **🎬 [VER VIDEO AQUÍ](https://drive.google.com/AQUI_VA_TU_LINK)** ← _Reemplazar con tu link de Google Drive_
   ```

3. Reemplazar con tu link real:
   ```markdown
   **🎬 [VER VIDEO AQUÍ](https://drive.google.com/file/d/TU_ID_AQUI/view)** ← _Video de demostración completa_
   ```

4. Guardar el archivo

---

## ✅ Paso 5: Verificar que Funciona

### 5.1. Probar Link
1. Copiar el link del README
2. Pegar en un navegador en modo incógnito (Ctrl+Shift+N)
3. Verificar que el video se reproduce SIN pedir inicio de sesión
4. Si pide inicio de sesión → revisar permisos del Paso 2.4

### 5.2. Verificar Duración
- El video debe durar entre **5 a 8 minutos**
- Si es más largo, considera editar

---

## 🎞️ Paso 6: Subir a GitHub (Opcional)

Si quieres guardar el link de forma permanente:

```powershell
# Desde la terminal en tu proyecto
git add README.md
git commit -m "docs: agregar link del video de demostración"
git push origin main
```

---

## 📊 Checklist Final

Antes de entregar, verifica:

- [ ] Video grabado (5-8 minutos)
- [ ] Subido a Google Drive
- [ ] Permisos configurados: "Cualquiera con el enlace"
- [ ] Link copiado correctamente
- [ ] README.md actualizado con el link
- [ ] Link probado en modo incógnito
- [ ] Video se reproduce correctamente
- [ ] Audio se escucha bien
- [ ] Pantalla se ve clara (texto legible)

---

## 🆘 Problemas Comunes

### "No tienes permiso para ver este video"
**Solución**: 
1. Drive → clic derecho en video → Compartir
2. Cambiar a "Cualquiera con el enlace"

### "Video muy pesado, tarda mucho en subir"
**Solución**: Comprimir el video
- Usar: https://www.freeconvert.com/video-compressor
- Calidad: Alta (720p o 1080p)
- Formato: MP4
- Target: < 500MB

### "Video se corta o se ve mal"
**Solución**:
- Grabar de nuevo con mejor configuración
- OBS: Bitrate 2500-5000 kbps
- Resolución: 1920x1080 (Full HD)
- FPS: 30

### "No sé qué decir en el video"
**Solución**:
- Leer el script en `docs/GUIA-VIDEO.md`
- Practicar 1-2 veces antes de grabar
- No tiene que ser perfecto, solo claro

---

## 📧 Alternativas a Google Drive

Si tienes problemas con Drive, puedes usar:

### YouTube (No listado)
1. Subir video a YouTube
2. Configurar como "No listado" (no público)
3. Copiar link
4. Actualizar README

### OneDrive
1. Subir a OneDrive
2. Clic derecho → Compartir
3. Copiar enlace
4. Actualizar README

---

## 💡 Tips Profesionales

1. **Nombre del archivo**: 
   - ✅ `Andes-Market-EKS-ConcaFlores.mp4`
   - ❌ `video-final-definitivo-v3-ESTE-SI.mp4`

2. **Thumbnail**: 
   - Google Drive muestra el primer frame
   - Comienza con tu nombre o título del proyecto

3. **Calidad**:
   - Mínimo 720p (1280x720)
   - Recomendado 1080p (1920x1080)

4. **Backup**:
   - Guarda el video original en tu PC
   - Por si acaso necesitas resubirlo

---

## ✨ Resultado Final

Tu README debe quedar así:

```markdown
## 🎥 Video de Demostración

> **IMPORTANTE**: El profesor requiere un video de 5-8 minutos mostrando el proyecto.

### 📹 Link del Video

**🎬 [VER VIDEO AQUÍ](https://drive.google.com/file/d/1xK3pQr8tY2mNvL9hW6zJ5aF4bC1dE0fG/view)** ← _Video de demostración completa_

**Duración**: 6:30 minutos  
**Plataforma**: Google Drive
```

---

¡Listo! Ahora solo graba, sube y actualiza el link. 🎬
