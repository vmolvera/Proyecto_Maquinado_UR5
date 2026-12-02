---
layout: default
title: 7. Resultados
nav_order: 8
---

# Resultados

La planificación del grabado de las letras **IBERO** generó una trayectoria cartesiana para la punta de la fresa. El recorrido reúne **66 objetivos** en **29 tramos**, con **127 s de tiempo planificado** y **1 271 muestras** a intervalos de 0.1 s. La gráfica de MATLAB muestra las referencias calculadas y el video de RoboDK documenta cómo se reproduce el recorrido en la estación virtual.

## Perfiles cartesianos calculados en MATLAB

[![Gráfica de MATLAB con tres paneles de posición, velocidad y aceleración del TCP sobre los ejes X, Y y Z](evidencia-perfiles-matlab.jpg)](evidencia-perfiles-matlab.jpg)

*Figura 1. Posición, velocidad y aceleración cartesianas deseadas de la punta de la fresa respecto al marco Superficie.*

| Panel | Qué se observa |
| --- | --- |
| Posición [mm] | X y Y describen el desplazamiento sobre la placa. En Z se distinguen el nivel de corte y los movimientos de descenso y retirada que permiten trasladar la herramienta entre trazos. |
| Velocidad [mm/s] | Los cambios de signo en X y Y indican inversiones del sentido de avance. En Z, la velocidad se mantiene cerca de cero durante el corte a profundidad constante y cambia de signo entre el descenso y la retirada. |
| Aceleración [mm/s²] | Los cambios más pronunciados en X se concentran aproximadamente entre los 20 y 25 s. El perfil se obtiene aplicando un gradiente numérico a las velocidades deseadas. |

La lectura conjunta permite distinguir cuándo la fresa recorre un trazo y cuándo cambia de altura. En los tramos de corte, la punta se desplaza en X e Y mientras Z permanece constante. Al terminar un trazo, la fresa se retira antes de trasladarse hacia el siguiente. La [sección Trayectorias](trayectorias.html) describe cómo se definieron esos movimientos.

## Ejecución en RoboDK

<video controls playsinline preload="metadata" width="720" style="max-width:100%;height:auto;" aria-label="Simulación final del maquinado IBERO en RoboDK">
  <source src="{{ '/evidencia-ejecucion-robodk.mp4' | relative_url }}" type="video/mp4">
  <a href="{{ '/evidencia-ejecucion-robodk.mp4' | relative_url }}">Ver grabación de la simulación</a>
</video>

*Video 1. Grabación de la simulación final en RoboDK con el UR5, la fresa y la placa IBERO.*

El video permite observar la secuencia de grabado y el movimiento de la fresa respecto a la placa. El script lleva el robot a la primera pose con `MoveJ` y después envía las poses cartesianas del recorrido con `MoveL`. La estación mantiene la fresa perpendicular a la placa durante esa secuencia.

[Descargar grabación MP4](evidencia-ejecucion-robodk.mp4) · [Descargar estación final](UR5.rdk)

## Alcance de los resultados

La gráfica caracteriza el movimiento previsto y el video muestra su reproducción en el entorno simulado. Los 127 s corresponden al tiempo de referencia en MATLAB. Cuantificar el error de seguimiento requeriría registrar la posición del TCP durante la ejecución y compararla con la referencia usando la misma base de tiempo.
