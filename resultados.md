---
layout: default
title: 7. Resultados
nav_order: 8
---

# Resultados

## Perfiles cartesianos calculados en MATLAB

[![Gráfica de MATLAB con tres paneles de posición, velocidad y aceleración del TCP sobre los ejes X, Y y Z](evidencia-perfiles-matlab.jpg)](evidencia-perfiles-matlab.jpg)

*Figura 1. Posición, velocidad y aceleración cartesianas deseadas de la punta de la fresa respecto al marco Superficie.*

| Panel | Lectura |
| --- | --- |
| Posición [mm] | X y Y describen el recorrido sobre la placa. Z alterna entre el nivel de corte y las alturas de retirada y desplazamiento. |
| Velocidad [mm/s] | Las curvas muestran los cambios de sentido en X y Y. En Z aparecen pulsos de signo opuesto durante el descenso y la retirada. |
| Aceleración [mm/s²] | Los cambios más pronunciados se observan alrededor de 20–25 s. La gráfica se obtiene al aplicar un gradiente numérico a las velocidades deseadas. |

El recorrido usa **66 objetivos, 127 s de tiempo planificado y 1 271 muestras** a intervalos de 0.1 s. La figura documenta las referencias que genera MATLAB para el movimiento. Para calcular un error de seguimiento haría falta registrar el TCP durante la ejecución y alinear ese registro con la referencia.

## Ejecución en RoboDK

<video controls playsinline preload="metadata" width="720" style="max-width:100%;height:auto;">
  <source src="{{ '/evidencia-ejecucion-robodk.mp4' | relative_url }}" type="video/mp4">
  <a href="{{ '/evidencia-ejecucion-robodk.mp4' | relative_url }}">Ver grabación de la simulación</a>
</video>

*Video 1. Grabación de la simulación en RoboDK, con el UR5, la fresa y la placa IBERO.*

[Descargar grabación MP4](evidencia-ejecucion-robodk.mp4) · [Descargar estación final](UR5.rdk)

## Visualización del surco

La animación geométrica muestra el trazo IBERO sobre la placa con una profundidad nominal de 1 mm. El STL permite inspeccionar la geometría del surco simulado.

[Ver animación del grabado](Video_Grabado_IBERO.mp4) · [Descargar placa grabada en STL](Placa_IBERO_grabada.stl)
