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
2. Resolver por Levenberg–Marquardt las poses del TCP en el punto de corte I_C y en la pose inclinada Aproximacion.
3. Implementar el control cinemático de posición del TCP mediante la pseudoinversa del Jacobiano.
4. Planificar el grabado con perfiles quínticos y curvas paramétricas de interpolación PCHIP.
5. Documentar los perfiles cartesianos, la ejecución en RoboDK y la geometría del surco.
