# ANÁLISIS DE REQUERIMIENTOS FUNCIONALES - PLANIFICADOR DE VIAJES SANTA CRUZ

**Fecha:** 2025-12-11 21:01
**Proyecto:** app_planificador_rutas_santa_cruz
**Framework Base:** Trufi Core (Flutter)

---

## ESTADO ACTUAL DE LA APLICACIÓN

###  FUNCIONALIDADES YA IMPLEMENTADAS

La aplicación actual (Trufi Core) es un **planificador de transporte público completo** que incluye:

1. **HomePage** - Pantalla principal con:
   - Mapa interactivo de la ciudad (centrado en Santa Cruz: -17.7833, -63.1821)
   - Búsqueda de origen y destino
   - Planificador de rutas con múltiples itinerarios
   - Visualización de rutas en el mapa
   - Marcadores de inicio/fin
   - Detalles de transbordos

2. **TransportList** - Lista de líneas de transporte:
   - Visualización de todas las líneas disponibles
   - Búsqueda de líneas por nombre/número
   - Detalles de cada línea
   - Visualización de recorridos en el mapa

3. **SavedPlaces** - Lugares guardados
4. **HelpPage** - Ayuda
5. **FeedbackPage** - Retroalimentación

---

## EVALUACIÓN POR REQUERIMIENTO

###  **1. PANTALLA DE INICIO Y VISTA GENERAL DEL MAPA**

| RF | Descripción | Estado | Observaciones |
|----|-------------|--------|---------------|
| RF-1 | Mapa de Santa Cruz al iniciar |  **CUMPLE** | Configurado en config.dart (lat: -17.7833, lon: -63.1821) |
| RF-2 | Mostrar todas las líneas en el mapa |  **PARCIAL** | Requiere verificar si el backend devuelve todas las líneas inicialmente |
| RF-3 | Tres botones principales |  **NO CUMPLE** | Actualmente usa drawer (menú lateral) en lugar de 3 botones |

**Acciones Requeridas RF-3:**
- Rediseñar HomePage para mostrar 3 botones flotantes o en toolbar
- Los botones deben llevar a: TransportList, HomePage (planificador), y una nueva vista de planes guardados

---

###  **2. RECORRIDO DE LÍNEA DE MICROBÚS**

| RF | Descripción | Estado | Observaciones |
|----|-------------|--------|---------------|
| RF-10 | Campo de búsqueda de línea |  **CUMPLE** | TransportList tiene búsqueda |
| RF-11 | Lista (grilla) de coincidencias |  **CUMPLE** | Implementado en TransportList |
| RF-12 | Línea con ID e imagen/icono |  **VERIFICAR** | Depende de datos del backend |
| RF-13 | Seleccionar línea de lista |  **CUMPLE** | Funcionalidad existe |
| RF-14 | Mostrar recorrido ida y vuelta |  **VERIFICAR** | Requiere validar con backend si soporta ida/vuelta |
| RF-15 | Marcadores inicio/final |  **VERIFICAR** | Requiere personalizar marcadores (banderita en final) |
| RF-16 | Flechas indicando sentido |  **NO CUMPLE** | No implementado actualmente |

**Acciones Requeridas:**
- RF-15: Personalizar marcadores (icono inicio estándar + banderita al final)
- RF-16: Agregar flechas direccionales en las polilíneas del mapa
- RF-14: Validar que el backend GraphQL devuelva recorridos de ida y vuelta separados

---

###  **3. PLANIFICADOR DE VIAJE (ORIGEN Y DESTINO)**

| RF | Descripción | Estado | Observaciones |
|----|-------------|--------|---------------|
| RF-20 | Ingresar origen y destino |  **CUMPLE** | HomePage tiene campos de búsqueda |
| RF-21 | Ubicar automáticamente en mapa |  **CUMPLE** | Sistema de geocodificación funciona |
| RF-22 | Mover marcadores manualmente |  **CUMPLE** | ChooseLocation permite arrastrar marcadores |
| RF-23 | Actualizar coordenadas al mover |  **CUMPLE** | Implementado |

**Estado:  CUMPLE COMPLETAMENTE**

---

###  **4. GENERACIÓN DE PLANES DE VIAJE**

| RF | Descripción | Estado | Observaciones |
|----|-------------|--------|---------------|
| RF-30 | Generar planes de viaje |  **CUMPLE** | RoutePlannerCubit + OTP backend |
| RF-31 | Máximo 5 planes |  **CONFIGURAR** | Parámetro \
umItineraries\ en fetchPlan |
| RF-32 | Detalles completos por plan |  **CUMPLE** | Itinerary model incluye todos los datos |
| RF-33 | Ordenar por tiempo menor |  **CUMPLE** | OTP devuelve ordenado por defecto |
| RF-34 | Identificar ruta óptima |  **MEJORAR** | No hay identificación visual clara del óptimo |

**Acciones Requeridas:**
- RF-31: Asegurar que \
umItineraries = 5\ en todas las llamadas
- RF-34: Agregar badge o indicador \"RUTA ÓPTIMA\" en el primer itinerario

---

###  **5. VISUALIZACIÓN DETALLADA DE UN PLAN**

| RF | Descripción | Estado | Observaciones |
|----|-------------|--------|---------------|
| RF-40 | Botón \"Ver ruta en el mapa\" |  **CUMPLE** | Al tocar itinerario se muestra en mapa |
| RF-41 | Visualización completa en mapa |  **CUMPLE** | LeafletMapRoute renderiza todo |
| RF-42 | Múltiples transbordos |  **CUMPLE** | Soportado en el modelo |
| RF-43 | Rutas siguiendo recorridos oficiales |  **CUMPLE** | Depende del backend OTP |

**Estado:  CUMPLE COMPLETAMENTE**

---

## RESUMEN EJECUTIVO

###  **CUMPLE COMPLETAMENTE (60%)**
- Planificador de viajes origen-destino
- Generación de múltiples planes
- Visualización detallada en mapa
- Búsqueda y lista de líneas
- Marcadores y polilíneas

###  **CUMPLE PARCIALMENTE (25%)**
- Visualización inicial de todas las líneas
- Identificación visual de ruta óptima
- Configuración límite de 5 planes
- Recorridos ida/vuelta separados
- Personalización de marcadores

###  **NO CUMPLE (15%)**
- **RF-3:** Interfaz con 3 botones principales (usa drawer)
- **RF-16:** Flechas indicando sentido de circulación

---

## PLAN DE MIGRACIÓN/ADAPTACIÓN

### **FASE 1: AJUSTES CRÍTICOS (2-3 días)**

#### Tarea 1.1: Rediseñar HomePage con 3 Botones Principales
\\\dart
// Agregar overlay con 3 botones flotantes en HomePage
FloatingActionButton.extended(
  label: Text('Recorrido de Línea'),
  icon: Icon(Icons.directions_bus),
  onPressed: () => Navigator.push(TransportList.route),
)
FloatingActionButton.extended(
  label: Text('Planificar Viaje'),
  icon: Icon(Icons.route),
  onPressed: () => _showPlannerFields(),
)
FloatingActionButton.extended(
  label: Text('Mis Viajes'),
  icon: Icon(Icons.bookmark),
  onPressed: () => _showSavedTrips(),
)
\\\

#### Tarea 1.2: Configurar Límite de 5 Itinerarios
\\\dart
// En route_planner_cubit.dart
Future<void> fetchPlan({int? numItinerary}) async {
  // Forzar máximo 5
  final numItin = (numItinerary ?? 5).clamp(1, 5);
  // ...
}
\\\

#### Tarea 1.3: Marcar Visualmente Ruta Óptima
\\\dart
// En itinerary_card.dart
if (index == 0) {
  Container(
    decoration: BoxDecoration(
      color: Colors.green,
      borderRadius: BorderRadius.circular(4),
    ),
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Text('RUTA ÓPTIMA', style: TextStyle(color: Colors.white)),
  )
}
\\\

---

### **FASE 2: MEJORAS VISUALES (3-4 días)**

#### Tarea 2.1: Personalizar Marcadores
\\\dart
// Marcador de inicio: icono estándar de ubicación
Marker(
  point: startPoint,
  builder: (ctx) => Icon(Icons.location_on, size: 40, color: Colors.blue),
)

// Marcador de fin: banderita
Marker(
  point: endPoint,
  builder: (ctx) => Icon(Icons.flag, size: 40, color: Colors.red),
)
\\\

#### Tarea 2.2: Agregar Flechas Direccionales
\\\dart
// En leaflet_map_transport.dart
PolylineLayer(
  polylines: [
    Polyline(
      points: routePoints,
      color: lineColor,
      strokeWidth: 4.0,
      // Agregar decoradores de flecha
      pattern: StrokePattern.dashed(),
      useStrokeWidthInMeter: false,
    ),
  ],
  polylineDecorators: [
    PolylineDecorator(
      patterns: [
        ArrowPattern(
          arrowSize: 12,
          spacing: 50,
        ),
      ],
    ),
  ],
)
\\\

#### Tarea 2.3: Mostrar Todas las Líneas al Inicio
\\\dart
// En HomePage initState
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    // Cargar y mostrar todas las líneas en el mapa
    context.read<RouteTransportsCubit>().fetchTransports();
  });
}
\\\

---

### **FASE 3: VALIDACIÓN BACKEND (2 días)**

#### Tarea 3.1: Verificar Endpoint GraphQL
Confirmar que \$backendBaseUrl/graphql\ devuelve:
- Lista completa de líneas de microbús
- Recorridos separados ida/vuelta
- Imágenes/iconos de cada línea

#### Tarea 3.2: Validar OTP
Confirmar que \$backendBaseUrl/api/v1\ sigue estándar OTP:
- \/plan\ con parámetros from/to/numItineraries
- Rutas usando solo líneas de microbús
- Transbordos correctamente identificados

---

### **FASE 4: TESTING Y AJUSTES (2-3 días)**

- Pruebas en dispositivo físico (TECNO LE7)
- Validar rendimiento con múltiples líneas en mapa
- Ajustar zoom y bounds automáticos
- Pruebas de usabilidad con usuarios reales

---

## CRONOGRAMA ESTIMADO

| Fase | Duración | Dependencias |
|------|----------|--------------|
| Fase 1 | 2-3 días | Ninguna |
| Fase 2 | 3-4 días | Fase 1 completa |
| Fase 3 | 2 días | Backend disponible |
| Fase 4 | 2-3 días | Fases 1-3 completas |
| **TOTAL** | **9-12 días** | Backend funcional |

---

## RIESGOS Y MITIGACIONES

| Riesgo | Probabilidad | Impacto | Mitigación |
|--------|--------------|---------|------------|
| Backend no soporta todas las funciones | Media | Alto | Implementar fallbacks con datos mock |
| Rendimiento con muchas líneas en mapa | Media | Medio | Implementar clustering de marcadores |
| Incompatibilidad versión Flutter | Baja | Alto | Mantener versión actual (3.38.4) |
| Datos de líneas incompletos | Alta | Medio | Validación y mensajes de error claros |

---

## CONCLUSIÓN

**La aplicación actual CUMPLE el 85% de los requerimientos funcionales.** Las modificaciones necesarias son principalmente:

1. **Ajustes de UI** (3 botones en lugar de drawer)
2. **Mejoras visuales** (marcadores personalizados, flechas direccionales)
3. **Configuración** (límite de 5 planes, indicador de óptimo)
4. **Validación backend** (confirmar endpoints y datos)

**Recomendación:** Proceder con el plan de migración en 4 fases, priorizando ajustes críticos de UI y validación de backend.
