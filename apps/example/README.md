# 🚍 Transporte Santa Cruz - App Móvil

App móvil basada en trufi-core para el transporte público de Santa Cruz de la Sierra, Bolivia.

## 🚀 Inicio Rápido

### Prerrequisitos
1. Flutter SDK (>=3.5.3)
2. Backend corriendo en `http://localhost:8000`

### Ejecutar el Backend
```bash
cd backend
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Ejecutar la App
```bash
cd trufi-core/apps/example
flutter pub get
flutter run
```

### Para Android con backend en otra IP
```bash
flutter run --dart-define=BACKEND_URL=http://192.168.1.100:8000
```

## 📁 Estructura

```
lib/
├── config.dart   # Variables de configuración (URLs, coordenadas)
└── main.dart     # Punto de entrada de la app
```

## ⚙️ Configuración

Edita `lib/config.dart` para cambiar:
- URLs del backend
- Coordenadas del centro del mapa
- Información de contacto

## 🗺️ Endpoints del Backend

| Endpoint | Uso en App |
|----------|------------|
| `/api/v1` | Planificación de rutas OTP |
| `/graphql` | Lista de líneas/rutas |
| `/api?q=...` | Búsqueda de lugares |
| `/reverse` | Reverse geocoding |
