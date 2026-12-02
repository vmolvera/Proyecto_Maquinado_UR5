---
layout: default
title: 6. Trayectorias
nav_order: 7
---

# Trayectorias

[t_ur5.m](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/t_ur5.m) transforma los objetivos de la [estación](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/UR5.rdk) al marco Superficie y construye un recorrido continuo para los siete grupos I, B, E, E2, R1, R2 y O. El TCP conserva la orientación perpendicular a la placa, con R = diag(1, −1, −1).

| Tramo | Planificación | Duración asignada |
| --- | --- | ---: |
| Descenso y retirada | Quíntica entre objetivos | 2 s cada uno |
| Traslado entre grupos | Quíntica entre objetivos | 4 s |
| Segmentos rectos de corte en I, E, E2 y R2 | Quíntica entre objetivos | 5 s por segmento |
| Corte de B, R1 y O | PCHIP por coordenada y avance temporal quíntico | 15 s por grupo |

El perfil s(h) = 10h³ − 15h⁴ + 6h⁵ normaliza el avance de cada tramo. La planificación abarca 127 s, con 66 objetivos y 1 271 muestras a intervalos de 0.1 s. El marco `Superficie ` termina en un espacio en la estación de entrega.

En la simulación, el script lleva el TCP al inicio con `MoveJ` y envía los siguientes puntos mediante `MoveL`. Los perfiles de posición, velocidad y aceleración corresponden a la referencia planificada.

[Ver la gráfica de MATLAB y la ejecución en RoboDK](resultados.html)
