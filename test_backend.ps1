# Script para probar el backend GraphQL
$uri = "https://planificador-de-rutas-de-micros-santa.onrender.com/graphql"

$query = @"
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
"@

$body = @{
    query = $query
} | ConvertTo-Json

try {
    Write-Host "Consultando backend..." -ForegroundColor Yellow
    $response = Invoke-RestMethod -Uri $uri -Method Post -Body $body -ContentType "application/json"
    
    Write-Host "`nRespuesta completa:" -ForegroundColor Green
    $response | ConvertTo-Json -Depth 10
    
    if ($response.data.patterns) {
        Write-Host "`n=== ANÁLISIS DE DUPLICADOS ===" -ForegroundColor Cyan
        
        # Agrupar por shortName
        $grouped = $response.data.patterns | Group-Object -Property { $_.route.shortName }
        
        Write-Host "`nTotal de patterns: $($response.data.patterns.Count)" -ForegroundColor Yellow
        Write-Host "Total de líneas únicas: $($grouped.Count)" -ForegroundColor Yellow
        
        Write-Host "`n=== LÍNEAS CON DUPLICADOS ===" -ForegroundColor Magenta
        foreach ($group in $grouped | Where-Object { $_.Count -gt 1 }) {
            Write-Host "`nLínea: $($group.Name) - Cantidad: $($group.Count)" -ForegroundColor White
            foreach ($pattern in $group.Group) {
                Write-Host "  - ID: $($pattern.id)" -ForegroundColor Gray
                Write-Host "    Code: $($pattern.code)" -ForegroundColor Gray
                Write-Host "    Name: $($pattern.name)" -ForegroundColor Gray
                Write-Host "    LongName: $($pattern.route.longName)" -ForegroundColor Gray
            }
        }
    }
} catch {
    Write-Host "Error: $_" -ForegroundColor Red
}
