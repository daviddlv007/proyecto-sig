# 🚀 DEPLOYMENT RÁPIDO - DIGITAL OCEAN

**Objetivo:** Desplegar backend con fix del bug de dirección en Digital Ocean y obtener URL HTTPS funcional.

**Tiempo estimado:** 90 minutos

---

## 📋 PREREQUISITOS

- ✅ Cuenta Digital Ocean (o crear una)
- ✅ Dominio DuckDNS (gratis): https://www.duckdns.org/
- ✅ VSCode con extensión Remote-SSH instalada
- ✅ Backend corregido (aplicaremos fix primero)

---

## PARTE 1️⃣: CREAR DROPLET DIGITAL OCEAN (5 min)

### 1.1 Crear Droplet

1. Login en https://cloud.digitalocean.com/
2. Click **"Create"** → **"Droplets"**
3. Configuración:
   - **Image:** Ubuntu 24.04 LTS
   - **Plan:** Basic - Regular
   - **CPU:** $6/month (1 GB RAM / 25 GB SSD)
   - **Datacenter:** Elegir más cercano (ejemplo: NYC1, SFO3)
   - **Authentication:** SSH Key (crear una nueva o usar existente)
   - **Hostname:** `backend-rutas`
   - **Tags:** `produccion`, `backend`

4. Click **"Create Droplet"**
5. **ANOTAR LA IP PÚBLICA** (ejemplo: `159.89.123.456`)

---

## PARTE 2️⃣: CONFIGURAR DUCKDNS (5 min)

### 2.1 Obtener Dominio Gratis

1. Ir a: https://www.duckdns.org/
2. Login con Google/GitHub
3. En **"sub domain"** escribir: `tu-proyecto-backend` (ejemplo: `backend-rutas-sc`)
4. En **"current ip"** pegar la IP del droplet: `159.89.123.456`
5. Click **"add domain"**
6. **COPIAR EL TOKEN** (lo necesitarás después)

**Tu URL será:** `https://backend-rutas-sc.duckdns.org`

---

## PARTE 3️⃣: CONECTAR VSCode AL SERVIDOR (10 min)

### 3.1 Instalar Extensión Remote-SSH

1. En VSCode: `Ctrl+Shift+X`
2. Buscar: **"Remote - SSH"**
3. Instalar la extensión de Microsoft

### 3.2 Configurar Conexión SSH

1. `Ctrl+Shift+P` → escribir **"Remote-SSH: Connect to Host"**
2. Click **"Configure SSH Hosts..."**
3. Elegir: `C:\Users\TU_USUARIO\.ssh\config`
4. Agregar:

```ssh
Host backend-digital-ocean
    HostName 159.89.123.456
    User root
    IdentityFile C:\Users\TU_USUARIO\.ssh\id_rsa
```

5. Guardar archivo
6. `Ctrl+Shift+P` → **"Remote-SSH: Connect to Host"**
7. Elegir **"backend-digital-ocean"**
8. Aceptar fingerprint
9. **¡Conectado!** VSCode ahora está dentro del servidor

---

## PARTE 4️⃣: INSTALAR DEPENDENCIAS EN SERVIDOR (15 min)

### 4.1 Actualizar Sistema

Desde la terminal de VSCode conectada al servidor:

```bash
# Actualizar paquetes
sudo apt update && sudo apt upgrade -y

# Instalar dependencias base
sudo apt install -y git curl wget python3.11 python3.11-venv python3-pip \
    postgresql-15 postgresql-15-postgis-3 \
    build-essential libpq-dev nginx certbot
```

### 4.2 Configurar PostgreSQL

```bash
# Iniciar PostgreSQL
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Crear base de datos y usuario
sudo -u postgres psql << EOF
CREATE DATABASE transporte_db;
CREATE USER backend_user WITH PASSWORD 'TuPasswordSegura123!';
ALTER USER backend_user WITH SUPERUSER;
GRANT ALL PRIVILEGES ON DATABASE transporte_db TO backend_user;
\c transporte_db
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE SCHEMA IF NOT EXISTS transporte;
GRANT ALL ON SCHEMA transporte TO backend_user;
\q
EOF
```

**ANOTAR:** 
- Usuario: `backend_user`
- Password: `TuPasswordSegura123!`
- Database: `transporte_db`

---

## PARTE 5️⃣: CLONAR Y ARREGLAR BACKEND (20 min)

### 5.1 Clonar Repositorio

```bash
# Crear directorio
mkdir -p /opt/backend
cd /opt/backend

# Clonar (ajustar URL si es tu fork)
git clone https://github.com/Oliver369X/Planificador-de-Rutas-de-Micros-Santa-Cruz.git .
```

### 5.2 APLICAR FIX DEL BUG DE DIRECCIÓN

Editar archivo: `/opt/backend/app/services/route_planner.py`

En VSCode remoto: `Ctrl+P` → `route_planner.py`

#### **Fix 1: Agregar método auxiliar** (línea ~90, después de `__init__`)

```python
    def _get_pattern_direction(self, pattern) -> str:
        """
        Determina dirección del pattern basado en geometría.
        Returns: 'north_east' o 'south_west'
        """
        try:
            coords_text = self.db.execute(text("""
                SELECT ST_AsText(geometry) 
                FROM transporte.patterns 
                WHERE id = :pid
            """), {"pid": pattern.id}).scalar()
            
            if not coords_text:
                return 'unknown'
            
            # Parsear LineString: "LINESTRING(-63.1821 -17.7834, -63.1825 -17.7830, ...)"
            coords_str = coords_text.replace('LINESTRING(', '').replace(')', '')
            points = coords_str.split(',')
            
            if len(points) < 2:
                return 'unknown'
            
            # Primer punto
            first = points[0].strip().split()
            lon1, lat1 = float(first[0]), float(first[1])
            
            # Último punto
            last = points[-1].strip().split()
            lon2, lat2 = float(last[0]), float(last[1])
            
            # Determinar dirección predominante
            # Si va hacia norte/este (coordenadas aumentan) = 'north_east'
            # Si va hacia sur/oeste (coordenadas disminuyen) = 'south_west'
            
            lat_diff = lat2 - lat1
            lon_diff = lon2 - lon1
            
            # Usar diferencia mayor para determinar dirección
            if abs(lat_diff) > abs(lon_diff):
                return 'north_east' if lat_diff > 0 else 'south_west'
            else:
                return 'north_east' if lon_diff > 0 else 'south_west'
                
        except Exception as e:
            logger.warning(f"Error determinando dirección de pattern {pattern.id}: {e}")
            return 'unknown'
    
    def _get_trip_direction(self, origin_lat: float, origin_lon: float, 
                           dest_lat: float, dest_lon: float) -> str:
        """
        Determina dirección del viaje origen->destino.
        Returns: 'north_east' o 'south_west'
        """
        lat_diff = dest_lat - origin_lat
        lon_diff = dest_lon - origin_lon
        
        if abs(lat_diff) > abs(lon_diff):
            return 'north_east' if lat_diff > 0 else 'south_west'
        else:
            return 'north_east' if lon_diff > 0 else 'south_west'
```

#### **Fix 2: Modificar `_find_routes_by_geometry`** (línea ~350)

Buscar esta sección:

```python
            for pattern in nearby_patterns:
                # Calcular distancia walking
```

Agregar ANTES de procesar el pattern:

```python
            # Determinar dirección del viaje
            trip_direction = self._get_trip_direction(origin_lat, origin_lon, dest_lat, dest_lon)
            
            for pattern in nearby_patterns:
                # ✅ VALIDAR DIRECCIÓN DEL PATTERN
                pattern_direction = self._get_pattern_direction(pattern)
                
                # Ignorar patterns en dirección contraria
                if pattern_direction != 'unknown' and pattern_direction != trip_direction:
                    continue
                
                # Calcular distancia walking
```

#### **Fix 3: Modificar `_find_transfer_routes_by_geometry`** (línea ~490)

Buscar:

```python
            for pattern1 in first_leg_patterns:
```

Agregar antes:

```python
            # Determinar dirección del viaje
            trip_direction = self._get_trip_direction(origin_lat, origin_lon, dest_lat, dest_lon)
            
            for pattern1 in first_leg_patterns:
                # ✅ VALIDAR DIRECCIÓN - Primera línea
                pattern1_direction = self._get_pattern_direction(pattern1)
                if pattern1_direction != 'unknown' and pattern1_direction != trip_direction:
                    continue
```

Y más abajo, buscar:

```python
                for pattern2 in second_leg_patterns:
```

Agregar después:

```python
                for pattern2 in second_leg_patterns:
                    # ✅ VALIDAR DIRECCIÓN - Segunda línea
                    pattern2_direction = self._get_pattern_direction(pattern2)
                    if pattern2_direction != 'unknown' and pattern2_direction != trip_direction:
                        continue
```

#### **Fix 4: Modificar `_find_triple_transfer_routes`** (línea ~750)

Aplicar la misma lógica de validación para las 3 líneas.

### 5.3 Guardar Cambios

```bash
# Verificar que los cambios se guardaron
git diff app/services/route_planner.py

# (Opcional) Commitear cambios localmente
git add app/services/route_planner.py
git commit -m "Fix: Validar dirección de patterns en route planner"
```

---

## PARTE 6️⃣: CONFIGURAR ENTORNO PYTHON (10 min)

```bash
cd /opt/backend

# Crear entorno virtual
python3.11 -m venv venv

# Activar entorno
source venv/bin/activate

# Instalar dependencias
pip install --upgrade pip
pip install -r requirements.txt
```

### 6.1 Crear archivo .env

```bash
nano /opt/backend/.env
```

**Contenido:**

```bash
DATABASE_URL=postgresql://backend_user:TuPasswordSegura123!@localhost:5432/transporte_db
SECRET_KEY=REEMPLAZAR_CON_CLAVE_GENERADA
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_HOURS=24
DEBUG=false
API_V1_STR=/api/v1
PROJECT_NAME=Planificador Rutas Micros SC
```

### 6.2 Generar SECRET_KEY

```bash
# Generar clave secreta
openssl rand -hex 32

# Copiar resultado y reemplazar en .env
nano /opt/backend/.env
# Pegar en SECRET_KEY=...
```

---

## PARTE 7️⃣: POBLAR BASE DE DATOS (10 min)

```bash
cd /opt/backend
source venv/bin/activate

# Ejecutar scraper para poblar base de datos
python scripts/scraper_guia_urbana.py
```

Esperar a que termine (puede tomar 5-10 minutos). Verás mensajes como:
```
✅ Línea 1: 70 paradas insertadas
✅ Línea 2: 65 paradas insertadas
...
```

### 7.1 Verificar Datos

```bash
sudo -u postgres psql transporte_db << EOF
SELECT COUNT(*) as total_lineas FROM transporte.lineas;
SELECT COUNT(*) as total_patterns FROM transporte.patterns;
SELECT COUNT(*) as total_paradas FROM transporte.paradas;
\q
EOF
```

Deberías ver números > 0 en cada tabla.

---

## PARTE 8️⃣: INSTALAR Y CONFIGURAR CADDY (15 min)

### 8.1 Instalar Caddy

```bash
# Instalar Caddy
sudo apt install -y debian-keyring debian-archive-keyring apt-transport-https curl
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
sudo apt update
sudo apt install caddy
```

### 8.2 Configurar Caddy

```bash
sudo nano /etc/caddy/Caddyfile
```

**Contenido (REEMPLAZAR `backend-rutas-sc` con tu subdominio DuckDNS):**

```caddy
backend-rutas-sc.duckdns.org {
    reverse_proxy localhost:8000
    
    encode gzip
    
    header {
        X-Frame-Options "SAMEORIGIN"
        X-Content-Type-Options "nosniff"
        X-XSS-Protection "1; mode=block"
        Strict-Transport-Security "max-age=31536000; includeSubDomains"
    }
    
    log {
        output file /var/log/caddy/backend.log
    }
}
```

### 8.3 Recargar Caddy

```bash
sudo systemctl restart caddy
sudo systemctl enable caddy
```

Caddy automáticamente obtendrá certificado SSL de Let's Encrypt.

---

## PARTE 9️⃣: CREAR SERVICIO SYSTEMD PARA BACKEND (10 min)

### 9.1 Crear archivo de servicio

```bash
sudo nano /etc/systemd/system/backend-rutas.service
```

**Contenido:**

```ini
[Unit]
Description=Backend Planificador Rutas Micros
After=network.target postgresql.service
Requires=postgresql.service

[Service]
Type=simple
User=root
WorkingDirectory=/opt/backend
Environment="PATH=/opt/backend/venv/bin"
EnvironmentFile=/opt/backend/.env
ExecStart=/opt/backend/venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000 --workers 2
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

### 9.2 Activar servicio

```bash
# Recargar systemd
sudo systemctl daemon-reload

# Iniciar servicio
sudo systemctl start backend-rutas

# Verificar estado
sudo systemctl status backend-rutas

# Habilitar auto-inicio
sudo systemctl enable backend-rutas
```

---

## PARTE 🔟: VERIFICAR FUNCIONAMIENTO (5 min)

### 10.1 Verificar localmente

```bash
# Verificar que backend responde
curl http://localhost:8000/api/v1/health

# Debería retornar JSON con status
```

### 10.2 Verificar desde Internet

**Abrir navegador y probar:**

```
https://backend-rutas-sc.duckdns.org/api/v1/health
https://backend-rutas-sc.duckdns.org/docs
```

Deberías ver:
- ✅ Certificado SSL válido (candado verde)
- ✅ JSON con información de salud
- ✅ Swagger UI en `/docs`

### 10.3 Probar endpoint de rutas

```
https://backend-rutas-sc.duckdns.org/otp/plan?fromPlace=-17.7834,-63.1821&toPlace=-17.7950,-63.1750
```

Debería retornar JSON con itinerarios.

---

## PARTE 1️⃣1️⃣: ACTUALIZAR APP FLUTTER (5 min)

### 11.1 Actualizar URL del backend

En tu proyecto Flutter, buscar archivo de configuración (probablemente `lib/config.dart` o similar):

```dart
// ANTES:
const String OTP_BASE_URL = 'https://planificador-rutas-micros-santa-cruz.onrender.com';

// DESPUÉS:
const String OTP_BASE_URL = 'https://backend-rutas-sc.duckdns.org';
```

### 11.2 Rebuild y probar

```bash
cd tu-proyecto-flutter
flutter clean
flutter pub get
flutter run
```

**¡Probar rutas y verificar que ahora muestra AMBAS direcciones!**

---

## 📊 COMANDOS ÚTILES DE MANTENIMIENTO

### Ver logs del backend

```bash
# Logs en tiempo real
sudo journalctl -u backend-rutas -f

# Últimas 100 líneas
sudo journalctl -u backend-rutas -n 100
```

### Reiniciar servicios

```bash
# Reiniciar backend
sudo systemctl restart backend-rutas

# Reiniciar Caddy
sudo systemctl restart caddy

# Reiniciar PostgreSQL
sudo systemctl restart postgresql
```

### Ver estado de servicios

```bash
sudo systemctl status backend-rutas
sudo systemctl status caddy
sudo systemctl status postgresql
```

### Actualizar código después de cambios

```bash
cd /opt/backend
git pull
source venv/bin/activate
pip install -r requirements.txt
sudo systemctl restart backend-rutas
```

### Backup de base de datos

```bash
# Crear backup
sudo -u postgres pg_dump transporte_db > /root/backup_$(date +%Y%m%d).sql

# Restaurar backup
sudo -u postgres psql transporte_db < /root/backup_20241211.sql
```

---

## 🔥 TROUBLESHOOTING

### Backend no arranca

```bash
# Ver errores específicos
sudo journalctl -u backend-rutas -n 50

# Verificar .env
cat /opt/backend/.env

# Probar manualmente
cd /opt/backend
source venv/bin/activate
uvicorn app.main:app --host 127.0.0.1 --port 8000
```

### Caddy no obtiene certificado SSL

```bash
# Verificar logs de Caddy
sudo journalctl -u caddy -n 50

# Verificar que DuckDNS apunta a IP correcta
curl https://www.duckdns.org/update?domains=backend-rutas-sc&token=TU_TOKEN&ip=

# Reintentar
sudo systemctl restart caddy
```

### PostgreSQL no conecta

```bash
# Verificar que está corriendo
sudo systemctl status postgresql

# Verificar conexión
sudo -u postgres psql -c "SELECT version();"

# Revisar logs
sudo tail -f /var/log/postgresql/postgresql-15-main.log
```

### No hay datos en la base de datos

```bash
cd /opt/backend
source venv/bin/activate

# Re-ejecutar scraper
python scripts/scraper_guia_urbana.py
```

---

## ✅ CHECKLIST FINAL

- [ ] Droplet Digital Ocean creado
- [ ] Dominio DuckDNS configurado apuntando a IP del droplet
- [ ] VSCode conectado remotamente al servidor
- [ ] PostgreSQL + PostGIS instalado y corriendo
- [ ] Base de datos `transporte_db` creada con schema `transporte`
- [ ] Backend clonado en `/opt/backend`
- [ ] Fix del bug de dirección aplicado en `route_planner.py`
- [ ] Entorno virtual Python creado y dependencias instaladas
- [ ] Archivo `.env` creado con SECRET_KEY generado
- [ ] Scraper ejecutado y datos poblados
- [ ] Caddy instalado y configurado
- [ ] Certificado SSL obtenido automáticamente
- [ ] Servicio systemd `backend-rutas` creado y corriendo
- [ ] URL `https://tu-dominio.duckdns.org/docs` accesible
- [ ] Endpoint `/otp/plan` probado y funcional
- [ ] App Flutter actualizada con nueva URL
- [ ] Rutas mostrando AMBAS direcciones (ida y vuelta)

---

## 🎯 TU URL FINAL

```
https://backend-rutas-sc.duckdns.org
```

**Usar en Flutter:**

```dart
const String OTP_BASE_URL = 'https://backend-rutas-sc.duckdns.org';
```

---

## 📞 SOPORTE RÁPIDO

Si algo falla, verificar en este orden:

1. **Backend corre?** → `sudo systemctl status backend-rutas`
2. **PostgreSQL funciona?** → `sudo systemctl status postgresql`
3. **Caddy funciona?** → `sudo systemctl status caddy`
4. **Logs tienen errores?** → `sudo journalctl -u backend-rutas -n 100`
5. **DuckDNS apunta bien?** → Verificar en https://www.duckdns.org/

---

**¡LISTO! Ahora tienes backend con fix deployado, SSL automático y URL funcional para Flutter.**

**Tiempo total:** ~90 minutos

**Costo:** $6/mes (solo droplet Digital Ocean)
