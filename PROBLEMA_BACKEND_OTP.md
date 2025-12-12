# 🚨 PROBLEMA CRÍTICO: OTP NO USA AMBOS SENTIDOS DE RUTA

## Resumen Ejecutivo

El backend OTP (Open Trip Planner) **NO está considerando ambas direcciones** (ida Y vuelta) al planificar rutas. Esto causa que las líneas solo aparezcan cuando el usuario planifica en la misma dirección que está registrada.

## Evidencia del Problema

### Caso 1: Cuarto Anillo → Aeropuerto (Sur → Norte)
- ✅ Aparecen: Líneas 119 y 127
- ❌ NO aparece: Línea 111 (a pesar de que SÍ cubre ese tramo)

### Caso 2: Aeropuerto → Cuarto Anillo (Norte → Sur)  
- ✅ Aparece: Línea 111
- ❌ NO aparecen: Líneas 119 y 127 (a pesar de que SÍ cubren ese tramo)

### Análisis GraphQL

La consulta al endpoint `/graphql` confirma que **AMBOS sentidos están registrados**:

```graphql
{
  patterns {
    id
    name
    code
    route {
      shortName
      longName
    }
  }
}
```

**Resultado:** Se obtienen patterns como `pattern:16:ida` y `pattern:16:vuelta` para cada línea.

## Causa Raíz

OTP está usando **solo UNO de los dos patterns** al momento de calcular rutas. Esto puede deberse a:

1. **GTFS mal configurado**: Los trips no tienen correctamente asignado el `direction_id`
   - `direction_id: 0` = Ida
   - `direction_id: 1` = Vuelta

2. **OTP no indexó correctamente**: Al construir el grafo, OTP no incluyó ambas direcciones

3. **Problema en router-config.json**: Puede tener configuraciones que excluyen ciertas direcciones

## Solución Requerida (BACKEND)

### 1. Verificar archivo GTFS

En `trips.txt` debe haber DOS trips por cada línea:

```csv
route_id,service_id,trip_id,direction_id,shape_id
15,weekday,15_ida,0,shape_15_ida
15,weekday,15_vuelta,1,shape_15_vuelta
```

### 2. Verificar shapes.txt

Debe haber geometrías SEPARADAS para ida y vuelta:

```csv
shape_id,shape_pt_lat,shape_pt_lon,shape_pt_sequence
shape_15_ida,-17.7833,-63.1821,1
shape_15_ida,-17.7840,-63.1825,2
...
shape_15_vuelta,-17.7840,-63.1825,1
shape_15_vuelta,-17.7833,-63.1821,2
```

### 3. Reconstruir índice OTP

Después de corregir el GTFS:

```bash
# Eliminar el grafo antiguo
rm -rf /var/otp/graphs/default/*.obj

# Reconstruir
java -Xmx4G -jar otp.jar --build --inMemory /var/otp/graphs/default
```

### 4. Verificar con consulta OTP

```
GET /otp/routers/default/plan
  ?fromPlace=-17.8231,-63.1661
  &toPlace=-17.6498,-63.1363
  &mode=TRANSIT,WALK
  &numItineraries=5
```

Debe devolver rutas usando líneas en **AMBOS sentidos** según la dirección del viaje.

## Workaround Temporal (Cliente)

La app ahora:
1. ✅ Muestra solo UNA línea en la lista (sin duplicados)
2. ✅ Mantiene AMBOS patterns en memoria para uso futuro
3. ⚠️ **NO PUEDE** forzar a OTP a usar ambos sentidos (esto es backend)

## Impacto en Usuarios

- 🔴 **CRÍTICO**: Los usuarios NO ven todas las opciones de transporte disponibles
- 🔴 Rutas sub-óptimas (requieren transbordos innecesarios)
- 🔴 Experiencia de usuario confusa (líneas aparecen/desaparecen según dirección)

## Próximos Pasos

1. ✅ **INMEDIATO**: Contactar al equipo del backend
2. ✅ **URGENTE**: Revisar y corregir archivo GTFS
3. ✅ **URGENTE**: Reconstruir índice OTP
4. ✅ **TESTING**: Verificar con casos reales (Cuarto Anillo ↔ Aeropuerto)

## Referencias Técnicas

- [OTP GTFS Documentation](https://docs.opentripplanner.org/en/latest/GTFS/)
- [GTFS Reference: trips.txt](https://gtfs.org/schedule/reference/#tripstxt)
- [GTFS Reference: direction_id](https://gtfs.org/schedule/reference/#direction_id-field-details)

---

**Documento creado**: 2025-12-11  
**Reportado por**: Sistema de análisis automático  
**Prioridad**: 🔴 CRÍTICA
