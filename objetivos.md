---
layout: default
title: 2. Objetivos
nav_order: 3
---

# Objetivos

## Objetivo general

Desarrollar y simular una solución de maquinado robotizado para grabar las letras **IBERO** sobre una placa con un robot **UR5**. Integrar el modelo cinemático del robot, el control de posición de la fresa y la planificación de sus movimientos en MATLAB, y reproducir el recorrido en RoboDK como demostración de una aplicación industrial de grabado automatizado.

## Objetivos específicos

1. **Cinemática directa.** Modelar el UR5 mediante la convención de Denavit–Hartenberg y calcular la posición y orientación del punto central de la herramienta (TCP) a partir de sus seis ángulos articulares. Obtener el Jacobiano geométrico del TCP para relacionar las velocidades de las articulaciones con el movimiento de la herramienta.
2. **Control cinemático.** Implementar en MATLAB un control de posición cartesiana mediante la pseudoinversa del Jacobiano. Evaluar en simulación la respuesta del TCP y su error de posición al llevarlo a un único punto fijo deseado en el espacio.
3. **Cinemática inversa.** Aplicar el algoritmo de Levenberg–Marquardt para obtener las configuraciones articulares de dos poses con orientaciones distintas. Resolver una pose de corte en `I_C` con la fresa perpendicular a la placa y una pose de aproximación en `Aproximacion` con una inclinación de 20° respecto a la orientación de corte. Comprobar los errores de posición y orientación de cada solución mediante cinemática directa.
4. **Planificación de trayectorias.** Combinar un polinomio quíntico para los segmentos rectos, el descenso, la retirada y los traslados entre trazos con curvas paramétricas interpoladas mediante PCHIP para los trazos curvos de las letras B, R y O. Obtener los perfiles cartesianos de posición, velocidad y aceleración del recorrido planificado.
5. **Simulación del maquinado.** Reproducir en RoboDK la secuencia de grabado de las letras IBERO y documentar el recorrido de la fresa mediante el video de la simulación y las gráficas de MATLAB.
