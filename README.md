# 🏥 Sistema de Telemedicina - La Guajira

Sistema integral de telemedicina diseñado para facilitar el acceso a servicios de salud en comunidades rurales de La Guajira, Colombia. La plataforma conecta pacientes con médicos mediante consultas remotas y proporciona contenido educativo sobre salud.

## 📋 Tabla de Contenidos

- [Características](#-características)
- [Arquitectura](#-arquitectura)
- [Tecnologías](#-tecnologías)
- [Requisitos Previos](#-requisitos-previos)
- [Instalación](#-instalación)
- [Configuración](#-configuración)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [API Endpoints](#-api-endpoints)
- [Modelos de Datos](#-modelos-de-datos)
- [Guía de Uso](#-guía-de-uso)
- [Scripts Disponibles](#-scripts-disponibles)
- [Autores](#-autores)

---

## 🎯 Características

### Para Pacientes
- ✅ Registro y autenticación segura
- 📱 Creación de consultas médicas remotas
- 📊 Visualización de historial de consultas
- 📚 Acceso a contenido educativo sobre salud
- 🌐 Soporte multiidioma (Español, Wayuunaiki, etc.)
- 👤 Gestión de perfil personal

### Para Médicos
- 🩺 Panel de control con estadísticas
- 📋 Gestión de consultas asignadas
- 💊 Diagnósticos y prescripción de tratamientos
- ✍️ Creación de contenido educativo
- 📈 Seguimiento de pacientes
- 🔔 Notificaciones de consultas pendientes

### Características Generales
- 🔐 Autenticación JWT
- 🛡️ Seguridad con Helmet.js
- 📱 Aplicación móvil multiplataforma (Flutter)
- 🎨 Interfaz intuitiva y responsiva
- 🌍 Consideración cultural para comunidades indígenas
- 📊 Sistema de priorización de consultas

---

## 🏗️ Arquitectura

El sistema sigue una arquitectura **cliente-servidor** con separación clara entre frontend y backend:

```
┌─────────────────────────────────────────────────────────┐
│                   APLICACIÓN MÓVIL                       │
│                    (Flutter/Dart)                        │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────────┐  │
│  │ Paciente │  │  Médico  │  │  Admin (futuro)      │  │
│  └──────────┘  └──────────┘  └──────────────────────┘  │
└────────────────────────┬────────────────────────────────┘
                         │ REST API (JSON)
                         │ JWT Authentication
┌────────────────────────▼────────────────────────────────┐
│                    BACKEND API                           │
│                 (Node.js + Express)                      │
│  ┌──────────────────────────────────────────────────┐  │
│  │  Controllers  │  Services  │  Middleware          │  │
│  └──────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────┘
                         │ Sequelize ORM
┌────────────────────────▼────────────────────────────────┐
│                   BASE DE DATOS                          │
│                    (PostgreSQL)                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────────┐  │
│  │ Usuarios │  │Consultas │  │  Contenido Educativo │  │
│  └──────────┘  └──────────┘  └──────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

---

## 🛠️ Tecnologías

### Backend
- **Runtime:** Node.js v18+
- **Framework:** Express.js 4.18
- **Base de Datos:** PostgreSQL 14+
- **ORM:** Sequelize 6.35
- **Autenticación:** JWT (jsonwebtoken)
- **Seguridad:** 
  - Helmet.js (headers seguros)
  - bcryptjs (encriptación de contraseñas)
  - CORS
- **Herramientas:**
  - Morgan (logging)
  - dotenv (variables de entorno)
  - Nodemon (desarrollo)

### Frontend
- **Framework:** Flutter 3.x
- **Lenguaje:** Dart 3.x
- **Paquetes principales:**
  - `http` - Cliente HTTP
  - `shared_preferences` - Almacenamiento local
  - `intl` - Internacionalización y formateo

### DevOps
- **Control de versiones:** Git
- **Gestión de paquetes:** npm (backend), pub (frontend)

---

## 📦 Requisitos Previos

### Backend
- Node.js >= 18.0.0
- PostgreSQL >= 14.0
- npm >= 9.0.0

### Frontend
- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0
- Android Studio / Xcode (para desarrollo móvil)
- Emulador Android/iOS o dispositivo físico

### Herramientas
- Git
- Editor de código (VS Code recomendado)

---

## 🚀 Instalación

### 1. Clonar el Repositorio

```bash
git clone https://github.com/tu-usuario/telemedicina-laguajira.git
cd telemedicina-laguajira
```

### 2. Configurar Backend

```bash
# Navegar a la carpeta del backend
cd backend

# Instalar dependencias
npm install

# Crear archivo de variables de entorno
cp .env.example .env

# Editar .env con tus configuraciones
nano .env
```

### 3. Configurar Base de Datos

```bash
# Conectar a PostgreSQL
psql -U postgres

# Crear base de datos
CREATE DATABASE telemedicina_db;

# Crear usuario (opcional)
CREATE USER telemedicina_user WITH PASSWORD 'tu_password_seguro';
GRANT ALL PRIVILEGES ON DATABASE telemedicina_db TO telemedicina_user;

# Salir
\q
```

### 4. Inicializar Base de Datos

```bash
# Ejecutar script de inicialización (crea tablas y datos de prueba)
npm run init-db
```

### 5. Configurar Frontend

```bash
# Navegar a la carpeta del frontend
cd ../frontend

# Instalar dependencias
flutter pub get

# Configurar URL del API en lib/config/api_config.dart
# Para emulador Android: http://10.0.2.2:3000/api
# Para emulador iOS: http://localhost:3000/api
# Para dispositivo físico: http://TU_IP_LOCAL:3000/api
```

---

## ⚙️ Configuración

### Variables de Entorno (Backend)

Crear archivo `.env` en la carpeta del backend:

```env
# Servidor
NODE_ENV=development
PORT=3000

# Base de Datos PostgreSQL
DB_HOST=localhost
DB_PORT=5432
DB_NAME=telemedicina_db
DB_USER=tu_usuario
DB_PASSWORD=tu_password

# JWT
JWT_SECRET=tu_clave_secreta_muy_segura_aqui
JWT_EXPIRE=7d

# CORS
ALLOWED_ORIGINS=http://localhost:3000,http://10.0.2.2:3000
```

### Configuración del API (Frontend)

Editar `lib/config/api_config.dart`:

```dart
class ApiConfig {
  // Para emulador Android
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  
  // Para emulador iOS
  // static const String baseUrl = 'http://localhost:3000/api';
  
  // Para dispositivo físico (usar tu IP local)
  // static const String baseUrl = 'http://192.168.1.100:3000/api';
  
  // Resto de la configuración...
}
```

---

## 📁 Estructura del Proyecto

### Backend

```
backend/
├── src/
│   ├── config/
│   │   └── database.js          # Configuración de Sequelize
│   ├── controllers/
│   │   ├── auth.controller.js   # Autenticación y registro
│   │   ├── consulta.controller.js
│   │   ├── contenido.controller.js
│   │   └── user.controller.js
│   ├── middleware/
│   │   └── auth.middleware.js   # Verificación JWT y roles
│   ├── models/
│   │   ├── index.js             # Relaciones entre modelos
│   │   ├── User.js
│   │   ├── Consulta.js
│   │   └── ContenidoEducativo.js
│   ├── routes/
│   │   ├── auth.routes.js
│   │   ├── consulta.routes.js
│   │   ├── contenido.routes.js
│   │   └── user.routes.js
│   ├── scripts/
│   │   └── initDatabase.js      # Script de inicialización
│   ├── app.js                   # Configuración Express
│   └── server.js                # Punto de entrada
├── .env                         # Variables de entorno
├── .gitignore
├── package.json
└── README.md
```

### Frontend

```
frontend/
├── lib/
│   ├── config/
│   │   └── api_config.dart      # Configuración del API
│   ├── models/
│   │   ├── user.dart
│   │   ├── consulta.dart
│   │   └── contenido_educativo.dart
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── home_screen.dart
│   │   ├── editar_perfil_screen.dart
│   │   ├── paciente/
│   │   │   ├── home_paciente_screen.dart
│   │   │   ├── perfil_screen.dart
│   │   │   ├── consultas_screen.dart
│   │   │   ├── nueva_consulta_screen.dart
│   │   │   └── contenido_screen.dart
│   │   └── medico/
│   │       ├── home_medico_screen.dart
│   │       ├── perfil_medico_screen.dart
│   │       ├── lista_consultas_screen.dart
│   │       └── crear_contenido_screen.dart
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── consulta_service.dart
│   │   ├── contenido_service.dart
│   │   └── user_service.dart
│   └── main.dart                # Punto de entrada
├── pubspec.yaml
└── README.md
```

---

## 🔌 API Endpoints

### Autenticación

| Método | Endpoint | Descripción | Auth |
|--------|----------|-------------|------|
| POST | `/api/auth/registro` | Registrar nuevo usuario | No |
| POST | `/api/auth/login` | Iniciar sesión | No |
| GET | `/api/auth/perfil` | Obtener perfil actual | Sí |

**Ejemplo - Registro:**
```json
POST /api/auth/registro
{
  "nombre": "María",
  "apellido": "González",
  "email": "maria@example.com",
  "password": "password123",
  "telefono": "3001234567",
  "comunidad": "Comunidad Wayuu - Uribia",
  "idioma": "wayuunaiki"
}
```

**Ejemplo - Login:**
```json
POST /api/auth/login
{
  "email": "maria@example.com",
  "password": "password123"
}

Response:
{
  "success": true,
  "data": {
    "usuario": {...},
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### Usuarios

| Método | Endpoint | Descripción | Auth | Roles |
|--------|----------|-------------|------|-------|
| GET | `/api/usuarios` | Listar usuarios | Sí | admin |
| GET | `/api/usuarios/medicos` | Listar médicos | Sí | Todos |
| GET | `/api/usuarios/:id` | Obtener usuario | Sí | Todos |
| PUT | `/api/usuarios/:id` | Actualizar usuario | Sí | admin, propio |
| DELETE | `/api/usuarios/:id` | Desactivar usuario | Sí | admin |

### Consultas

| Método | Endpoint | Descripción | Auth | Roles |
|--------|----------|-------------|------|-------|
| POST | `/api/consultas` | Crear consulta | Sí | paciente |
| GET | `/api/consultas` | Listar consultas | Sí | Todos |
| GET | `/api/consultas/:id` | Obtener consulta | Sí | Todos |
| PUT | `/api/consultas/:id` | Actualizar consulta | Sí | médico, admin |
| DELETE | `/api/consultas/:id` | Eliminar consulta | Sí | admin, paciente (propia) |

**Ejemplo - Crear Consulta:**
```json
POST /api/consultas
Headers: { "Authorization": "Bearer TOKEN" }
{
  "motivo": "Dolor de cabeza persistente",
  "sintomas": "Dolor intenso en la región frontal desde hace 3 días",
  "prioridad": "media",
  "tipo_consulta": "primera_vez"
}
```

**Ejemplo - Actualizar Consulta (Médico):**
```json
PUT /api/consultas/:id
Headers: { "Authorization": "Bearer TOKEN" }
{
  "diagnostico": "Cefalea tensional",
  "tratamiento": "Ibuprofeno 400mg cada 8 horas durante 5 días",
  "estado": "completada",
  "notas_medicas": "Recomendar técnicas de relajación"
}
```

### Contenido Educativo

| Método | Endpoint | Descripción | Auth | Roles |
|--------|----------|-------------|------|-------|
| POST | `/api/contenido` | Crear contenido | Sí | médico, admin |
| GET | `/api/contenido` | Listar contenidos | Sí | Todos |
| GET | `/api/contenido/:id` | Obtener contenido | Sí | Todos |
| PUT | `/api/contenido/:id` | Actualizar contenido | Sí | médico, admin |
| DELETE | `/api/contenido/:id` | Eliminar contenido | Sí | médico, admin |
| GET | `/api/contenido/categorias` | Listar categorías | Sí | Todos |

**Ejemplo - Crear Contenido:**
```json
POST /api/contenido
Headers: { "Authorization": "Bearer TOKEN" }
{
  "titulo": "Prevención de deshidratación",
  "descripcion": "Guía básica para prevenir la deshidratación",
  "contenido": "La deshidratación ocurre cuando...",
  "categoria": "prevencion",
  "idioma": "español",
  "tipo_contenido": "texto",
  "publicado": true,
  "tags": ["hidratación", "prevención", "salud"],
  "dificultad": "basico"
}
```

---

## 📊 Modelos de Datos

### Usuario (User)

```javascript
{
  id: UUID,                    // Identificador único
  nombre: String(100),         // Nombre del usuario
  apellido: String(100),       // Apellido del usuario
  email: String(150),          // Email único
  password: String(255),       // Contraseña encriptada
  rol: ENUM,                   // 'paciente', 'medico', 'admin'
  telefono: String(20),        // Teléfono de contacto
  comunidad: String(100),      // Comunidad indígena
  idioma: String(50),          // Idioma preferido
  fecha_nacimiento: DATE,      // Fecha de nacimiento
  genero: ENUM,                // 'masculino', 'femenino', 'otro'
  activo: Boolean,             // Estado de la cuenta
  created_at: TIMESTAMP,
  updated_at: TIMESTAMP
}
```

### Consulta

```javascript
{
  id: UUID,
  paciente_id: UUID,           // FK a Usuario
  medico_id: UUID,             // FK a Usuario (nullable)
  motivo: TEXT,                // Motivo de la consulta
  sintomas: TEXT,              // Descripción de síntomas
  diagnostico: TEXT,           // Diagnóstico médico
  tratamiento: TEXT,           // Tratamiento recomendado
  estado: ENUM,                // 'pendiente', 'en_proceso', 'completada', 'cancelada'
  prioridad: ENUM,             // 'baja', 'media', 'alta', 'urgente'
  fecha_consulta: TIMESTAMP,   // Fecha programada
  fecha_atencion: TIMESTAMP,   // Fecha de atención
  notas_medicas: TEXT,         // Notas adicionales
  tipo_consulta: ENUM,         // 'primera_vez', 'seguimiento', 'urgencia'
  created_at: TIMESTAMP,
  updated_at: TIMESTAMP
}
```

### Contenido Educativo (ContenidoEducativo)

```javascript
{
  id: UUID,
  titulo: String(200),
  descripcion: TEXT,
  contenido: TEXT,             // HTML o Markdown
  categoria: ENUM,             // 'prevencion', 'nutricion', 'higiene', etc.
  idioma: String(50),
  tipo_contenido: ENUM,        // 'texto', 'video', 'audio', 'infografia'
  url_multimedia: String(500), // URL si aplica
  autor_id: UUID,              // FK a Usuario
  publicado: Boolean,
  vistas: Integer,
  tags: Array<String>,
  dificultad: ENUM,            // 'basico', 'intermedio', 'avanzado'
  created_at: TIMESTAMP,
  updated_at: TIMESTAMP
}
```

### Relaciones

```
Usuario (Paciente) ---< Consultas (como paciente)
Usuario (Médico) ---< Consultas (como médico)
Usuario (Médico) ---< ContenidoEducativo (como autor)
```

---

## 📱 Guía de Uso

### Inicio de Sesión

1. **Primera vez:**
   - Abrir la aplicación
   - Presionar "Registrarse"
   - Completar el formulario con datos personales
   - Seleccionar comunidad e idioma (opcional)
   - Crear cuenta

2. **Usuarios existentes:**
   - Ingresar email y contraseña
   - Presionar "Iniciar Sesión"

### Para Pacientes

#### Crear una Consulta

1. En el menú principal, seleccionar "Nueva Consulta"
2. Completar:
   - Motivo de la consulta
   - Descripción detallada de síntomas
   - Nivel de prioridad
   - Médico preferido (opcional)
3. Presionar "Crear Consulta"
4. Esperar respuesta del médico

#### Ver Historial

1. Seleccionar "Mis Consultas"
2. Ver lista de consultas con estados:
   - 🟠 Pendiente: Esperando atención
   - 🔵 En Proceso: Siendo revisada
   - 🟢 Completada: Con diagnóstico
3. Tocar una consulta para ver detalles completos

#### Acceder a Contenido Educativo

1. Seleccionar "Educación"
2. Filtrar por categoría
3. Leer artículos sobre salud
4. Aprender sobre prevención y cuidados

### Para Médicos

#### Revisar Consultas

1. En el panel principal, ver estadísticas
2. Seleccionar "Ver Consultas Asignadas"
3. Priorizar según urgencia
4. Abrir consulta para revisar

#### Responder Consulta

1. Abrir consulta pendiente
2. Revisar motivo y síntomas del paciente
3. Completar:
   - Diagnóstico
   - Tratamiento recomendado
   - Notas médicas adicionales
4. Cambiar estado a "Completada"
5. Guardar cambios

#### Crear Contenido Educativo

1. Seleccionar "Crear Contenido"
2. Completar:
   - Título descriptivo
   - Resumen corto
   - Contenido completo
   - Categoría
   - Nivel de dificultad
   - Etiquetas (tags)
3. Decidir si publicar inmediatamente
4. Guardar

---

## 🔧 Scripts Disponibles

### Backend

```bash
# Iniciar servidor en modo desarrollo
npm run dev

# Iniciar servidor en modo producción
npm start

# Inicializar base de datos con datos de prueba
npm run init-db
```

### Frontend

```bash
# Ejecutar en modo desarrollo
flutter run

# Compilar para Android (APK)
flutter build apk

# Compilar para iOS
flutter build ios

# Ejecutar tests
flutter test

# Obtener dependencias
flutter pub get

# Limpiar proyecto
flutter clean
```

---

## 🧪 Datos de Prueba

Después de ejecutar `npm run init-db`, se crearán los siguientes usuarios:

### Administrador
- **Email:** admin@telemedicina.com
- **Password:** admin123
- **Rol:** admin

### Médico
- **Email:** medico@telemedicina.com
- **Password:** medico123
- **Rol:** medico
- **Nombre:** Dr. Carlos Pérez

### Pacientes

**Paciente 1:**
- **Email:** paciente1@test.com
- **Password:** paciente123
- **Nombre:** María González
- **Comunidad:** Comunidad Wayuu - Uribia

**Paciente 2:**
- **Email:** paciente2@test.com
- **Password:** paciente123
- **Nombre:** José Martínez
- **Comunidad:** Comunidad Arhuaco - Manaure

---

## 🔐 Seguridad

### Implementaciones de Seguridad

1. **Autenticación JWT:**
   - Tokens con expiración configurable
   - Tokens almacenados de forma segura en el dispositivo
   - Verificación en cada petición protegida

2. **Encriptación:**
   - Contraseñas hasheadas con bcrypt (10 rounds)
   - Nunca se devuelven contraseñas en las respuestas

3. **Headers de Seguridad:**
   - Helmet.js configurado
   - CORS restringido a orígenes permitidos
   - Protección XSS

4. **Validación:**
   - Validación de datos en backend
   - Sanitización de inputs
   - Manejo de errores centralizado

### Recomendaciones de Seguridad

- ⚠️ Cambiar `JWT_SECRET` en producción
- ⚠️ Usar HTTPS en producción
- ⚠️ Implementar rate limiting
- ⚠️ Configurar variables de entorno correctamente
- ⚠️ Mantener dependencias actualizadas
- ⚠️ Realizar backups regulares de la base de datos

---

## 🚀 Despliegue

### Backend (Node.js)

#### Opción 1: Heroku

```bash
# Instalar Heroku CLI
# Login en Heroku
heroku login

# Crear aplicación
heroku create tu-app-telemedicina

# Configurar PostgreSQL
heroku addons:create heroku-postgresql:hobby-dev

# Configurar variables de entorno
heroku config:set JWT_SECRET=tu_secreto_super_seguro
heroku config:set NODE_ENV=production

# Desplegar
git push heroku main

# Ejecutar migraciones
heroku run npm run init-db
```

#### Opción 2: VPS (DigitalOcean, AWS, etc.)

```bash
# En el servidor
# Instalar Node.js y PostgreSQL
# Clonar repositorio
git clone [url-repositorio]
cd backend

# Instalar dependencias
npm install --production

# Configurar variables de entorno
nano .env

# Iniciar con PM2
npm install -g pm2
pm2 start server.js --name telemedicina-api
pm2 save
pm2 startup
```

### Frontend (Flutter)

#### Android

```bash
# Compilar APK
flutter build apk --release

# Compilar App Bundle (para Google Play)
flutter build appbundle --release

# Los archivos estarán en:
# build/app/outputs/flutter-apk/app-release.apk
# build/app/outputs/bundle/release/app-release.aab
```

#### iOS

```bash
# Compilar para iOS
flutter build ios --release

# Abrir Xcode para distribuir
open ios/Runner.xcworkspace
```

---

## 🐛 Solución de Problemas

### Backend

**Error de conexión a PostgreSQL:**
```bash
# Verificar que PostgreSQL esté corriendo
sudo systemctl status postgresql

# Verificar credenciales en .env
# Verificar que la base de datos existe
psql -U postgres -l
```

**Error de puerto ocupado:**
```bash
# Cambiar el puerto en .env
PORT=3001
```

**Errores de dependencias:**
```bash
# Limpiar node_modules
rm -rf node_modules package-lock.json
npm install
```

### Frontend

**Error de conexión al API:**
```dart
// Verificar URL en api_config.dart
// Para Android emulator: http://10.0.2.2:3000/api
// Para iOS emulator: http://localhost:3000/api
// Para dispositivo físico: http://TU_IP:3000/api
```

**Error al compilar:**
```bash
# Limpiar proyecto
flutter clean
flutter pub get
flutter run
```

**Problemas con permisos Android:**
```xml
<!-- Agregar en android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.INTERNET"/>
```

---

## 📈 Roadmap

### Versión 1.1 (Próxima)
- [ ] Notificaciones push
- [ ] Chat en tiempo real médico-paciente
- [ ] Videoconsultas
- [ ] Historial médico detallado
- [ ] Recordatorios de medicamentos

### Versión 1.2
- [ ] Integración con laboratorios
- [ ] Sistema de citas programadas
- [ ] Pagos en línea
- [ ] Recetas médicas digitales
- [ ] Exportar historial a PDF

### Versión 2.0
- [ ] Inteligencia Artificial para triaje
- [ ] Análisis de síntomas
- [ ] Dashboard para administradores
- [ ] Reportes y estadísticas avanzadas
- [ ] API pública para integraciones

---

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add: nueva característica'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

### Estándares de Código

- **Backend:** Seguir ESLint y Prettier
- **Frontend:** Seguir Dart style guide
- **Commits:** Usar conventional commits
- **Documentación:** Actualizar README si es necesario

---

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver archivo `LICENSE` para más detalles.

---

## 👥 Autores

**Proyecto de Grado - Universidad Nacional Abierta y a Distancia (UNAD)**

- **Rafael Mendoza** - Desarrollo Backend y Arquitectura del Sistema
- **Aldair Maestre** - Desarrollo Frontend y Diseño de Interfaz

**Curso:** Proyecto de grado (Código: 202016907)  
**Programa:** Ingeniería de Sistemas  
**Escuela:** Ciencias Básicas, Tecnología e Ingeniería (ECBTI)

---

## 🎓 Contexto Académico

Este proyecto corresponde a la **Fase 4: Desarrollo de la propuesta Ingenieril del proyecto** del curso Proyecto de Grado de la UNAD.

### Objetivo del Proyecto

Desarrollar una solución informática mediante metodologías ágiles para obtener un **prototipo funcional con nivel de maduración tecnológica TRL5**, enfocado en mejorar el acceso a servicios de salud en comunidades rurales de La Guajira, Colombia.

### Alcance Académico

- ✅ Implementación de metodología de desarrollo ágil
- ✅ Análisis y documentación de requerimientos
- ✅ Desarrollo de prototipo funcional TRL5
- ✅ Código fuente gestionado en GitHub
- ✅ Video demostrativo del funcionamiento del sistema
- ✅ Documentación técnica completa

---

## 🙏 Agradecimientos

- **Comunidades indígenas de La Guajira** por su invaluable colaboración e inspiración
- **Universidad Nacional Abierta y a Distancia (UNAD)** por el apoyo académico y recursos proporcionados
- **Tutor del curso** por la orientación y retroalimentación durante el desarrollo del proyecto
- **Compañeros de grupo** por las discusiones constructivas en los foros de aprendizaje
- **Médicos y pacientes** que participaron en las pruebas piloto del sistema

---

## 📞 Contacto y Soporte

### Autores del Proyecto
- **Rafael Mendoza**
  - Email: rafa22mendoza@hotmail.com
  - Rol: Líder Técnico - Backend

- **Aldair Maestre**
  - Email: [correo_aldair]
  - Rol: Líder de Desarrollo - Frontend

### Repositorio y Documentación
- **GitHub:** [Repositorio del Proyecto](https://github.com/tu-usuario/telemedicina-laguajira)
- **Issues:** Para reportar bugs o solicitar características
- **Wiki:** Documentación técnica extendida

### Soporte Académico
- **Universidad:** Universidad Nacional Abierta y a Distancia (UNAD)
- **Escuela:** ECBTI - Escuela de Ciencias Básicas, Tecnología e Ingeniería
- **Curso:** 202016907 - Proyecto de grado

---

## 📚 Recursos Adicionales

### Documentación Técnica
- [Node.js Documentation](https://nodejs.org/docs) - Runtime del backend
- [Express.js Guide](https://expressjs.com/guide) - Framework web
- [Sequelize Documentation](https://sequelize.org/docs) - ORM para PostgreSQL
- [Flutter Documentation](https://docs.flutter.dev/) - Framework móvil
- [PostgreSQL Documentation](https://www.postgresql.org/docs/) - Sistema de base de datos

### Metodologías y Buenas Prácticas
- [Metodologías Ágiles de Desarrollo](https://www.agilealliance.org/) - Scrum, Kanban
- [Technology Readiness Levels (TRL)](https://minciencias.gov.co/sites/default/files/upload/convocatoria/anexo_1._technology_readiness_levels_-_trl.pdf) - Niveles de madurez tecnológica
- [Git Best Practices](https://git-scm.com/book/en/v2) - Control de versiones
- [REST API Design](https://restfulapi.net/) - Diseño de APIs RESTful

### Tutoriales Relacionados
- [JWT Authentication with Node.js](https://jwt.io/introduction) - Autenticación segura
- [Flutter REST API Integration](https://flutter.dev/docs/cookbook/networking) - Consumo de APIs
- [PostgreSQL Best Practices](https://wiki.postgresql.org/wiki/Don%27t_Do_This) - Optimización de BD
- [Ciclo de vida de desarrollo ágil de software seguro](https://elibro-net.bibliotecavirtual.unad.edu.co/es/ereader/unad/197008) - Recurso UNAD

### Referencias Bibliográficas (Normas APA)

Miguel, H. B., & Luis Eduardo, B. R. (2020). *Ciclo de vida de desarrollo ágil de software seguro*. Editorial Los Libertadores. https://elibro-net.bibliotecavirtual.unad.edu.co/es/ereader/unad/197008

Genero, M., Piattini, M., & Calero, C. (2005). *Metrics For Software Conceptual Models*. Imperial College Press.

Armijos Carrión, J. L., Morocho Román, R. F., Redrován Castillo, F. F., & Apolinario, D. A. T. (2021). Estado Del Arte: Métricas Del Desarrollo De Software Móvil. *3C Tecnologia, 10*(3), 17–37. https://doi.org/10.17993/3ctecno/2021.v10n3e39.17-37

---

<div align="center">

**Desarrollado con ❤️ para mejorar el acceso a la salud en La Guajira**

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![Node](https://img.shields.io/badge/node-%3E%3D18.0.0-brightgreen.svg)
![Flutter](https://img.shields.io/badge/flutter-%3E%3D3.0.0-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

</div>
