---
layout: default
title: 2. Objetivos
nav_order: 3
---

# Objetivos

## Objetivo general

Modelar y simular el grabado de las letras **IBERO** con un UR5, desde el cálculo de la pose de la fresa hasta la reproducción de la trayectoria sobre la placa en RoboDK.

## Objetivos específicos

1. Obtener la cinemática directa mediante Denavit–Hartenberg y calcular el Jacobiano geométrico del TCP.
2. Resolver por Levenberg–Marquardt las poses del TCP en el punto de corte `I_C` y en la pose inclinada `Aproximacion`.
3. Implementar el control cinemático de posición del TCP mediante la pseudoinversa del Jacobiano y evaluar la respuesta ante un punto fijo.
4. Planificar el recorrido de grabado con interpolación quíntica y con curvas paramétricas en las letras B, R y O.
5. Visualizar la trayectoria y el surco simulado, y documentar la evidencia con el video y el modelo de la placa.
