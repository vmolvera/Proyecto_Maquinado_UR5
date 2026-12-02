---
layout: default
title: 6. Trayectorias
nav_order: 7
---

# Trayectorias

[t_ur5.m](t_ur5.m) toma los objetivos de la estación [UR5.rdk](UR5.rdk), los expresa en el marco **Superficie** y construye un solo recorrido para los siete grupos de trazos I, B, E, E2, R1, R2 y O. El TCP mantiene la orientación perpendicular definida por R = diag(1, −1, −1) durante ese recorrido.

| Tramo | Planificación | Duración asignada |
| --- | --- | ---: |
| Descenso y retirada | Quíntica entre dos objetivos | 2 s cada uno |
| Traslado entre grupos sobre la superficie | Quíntica entre dos objetivos | 4 s |
| Cada segmento recto de corte en I, E, E2 y R2 | Quíntica entre dos objetivos | 5 s |
| Corte de B, R1 y O | PCHIP por coordenada con longitud de cuerda normalizada y avance temporal quíntico | 15 s por grupo |

El perfil temporal se obtiene con s(h) = 10h³ − 15h⁴ + 6h⁵, donde h recorre de 0 a 1 en cada tramo. La planificación usa 66 objetivos nombrados, abarca 127 s de tiempo de referencia y produce 1 271 muestras con paso de 0.1 s. El script comprueba la orientación de los objetivos, la altura positiva en los traslados y la profundidad constante dentro de cada grupo de corte.

En la estación publicada, el nombre del marco termina con un espacio. El script busca `Superficie ` de forma explícita y comprueba que la estación contiene los elementos requeridos. El robot de la entrega aparece como `UR5 - Maquinado IBERO` en el árbol de RoboDK.

## Perfiles y reproducción

La figura reúne la posición, velocidad y aceleración deseadas de X, Y y Z en tres paneles. La aceleración graficada se calcula con el gradiente de la velocidad. Las unidades son mm, mm/s y mm/s², con el tiempo en segundos.

Para reproducir el recorrido en simulación, el script lleva el TCP al punto inicial con `MoveJ` y envía las muestras restantes mediante `MoveL`. Los tiempos de la gráfica corresponden al perfil planificado. Medir la duración de la reproducción en RoboDK requiere un registro independiente.

[Ver la gráfica de MATLAB y la ejecución en RoboDK](resultados.html)
