---
layout: default
title: 7. Resultados
nav_order: 8
---

# Resultados

## Evidencia de la simulación

El video presenta una visualización geométrica del grabado a partir de la trayectoria definida en RoboDK. La estación también puede reproducir el movimiento del UR5. Su macro de Python calcula la posición de la fresa y actualiza la malla del bloque en las zonas recorridas bajo la superficie.

<video controls preload="metadata" width="720" poster="{{ '/vista-grabado.jpg' | relative_url }}" style="max-width: 100%; height: auto;">
  <source src="{{ '/Video_Grabado_IBERO.mp4' | relative_url }}" type="video/mp4">
</video>

[Descargar video](Video_Grabado_IBERO.mp4) · [Descargar placa grabada en STL](Placa_IBERO_grabada.stl)

## Datos disponibles

| Elemento | Evidencia |
| --- | --- |
| Programa de maquinado | Estación `UR5_Grabado_IBERO.rdk` |
| Profundidad nominal | 1 mm en los objetivos de corte |
| Datos de la trayectoria | 69 objetivos en `objetivos_IBERO.csv`, con posición y articulaciones |
| Registro visual | Video de aproximadamente 23 segundos y modelo STL de la placa |
| Validación numérica | El código está preparado para reportar errores de pose y comparar los perfiles de rapidez. Las salidas numéricas de MATLAB quedan pendientes de incorporar al portafolio. |

El surco mostrado corresponde a una simulación geométrica. La profundidad y la calidad superficial en una pieza real quedan pendientes de medición.
