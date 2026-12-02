---
layout: default
title: 7. Resultados
nav_order: 8
---

# Resultados

## Perfiles cartesianos calculados en MATLAB

[![Gráfica de MATLAB con los perfiles de posición, velocidad y aceleración del TCP](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/evidencia-perfiles-matlab.jpg)](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/evidencia-perfiles-matlab.jpg)

*Figura 1. Referencias cartesianas de la punta de la fresa respecto al marco Superficie.*

| Panel | Lectura |
| --- | --- |
| Posición [mm] | X e Y describen el recorrido sobre la placa. Z alterna entre el nivel de corte y las alturas de retirada. |
| Velocidad [mm/s] | Las curvas muestran los cambios de sentido en X e Y. Los pulsos de Z corresponden al descenso y a la retirada. |
| Aceleración [mm/s²] | Los cambios más pronunciados se observan alrededor de 20–25 s. La gráfica usa el gradiente numérico de las velocidades deseadas. |

El recorrido usa **66 objetivos, 127 s de tiempo planificado y 1 271 muestras** a intervalos de 0.1 s. Para calcular el error de seguimiento se requiere registrar el TCP durante la ejecución y alinear ese registro con la referencia.

## Ejecución en RoboDK

<video controls playsinline preload="metadata" width="720" style="max-width:100%;height:auto;">
  <source src="https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/evidencia-ejecucion-robodk.mp4" type="video/mp4">
</video>

*Video 1. Simulación del grabado con el UR5, la fresa y la placa IBERO.*

[Descargar grabación MP4](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/evidencia-ejecucion-robodk.mp4) · [Descargar estación final](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/UR5.rdk)

## Visualización del surco

La animación geométrica muestra el trazo IBERO sobre la placa con una profundidad nominal de 1 mm. El STL permite inspeccionar la geometría del surco simulado.

[Ver animación del grabado](Video_Grabado_IBERO.mp4) · [Descargar placa grabada en STL](Placa_IBERO_grabada.stl)
