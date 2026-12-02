---
layout: default
title: 5. Control cinemático
nav_order: 6
---

# Control cinemático

[cc_ur5.m](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/cc_ur5.m) calcula la posición del TCP en el marco base y aplica realimentación cartesiana mediante la pseudoinversa del Jacobiano lineal de 3 × 6.

**q̇ = pinv(J) · (Ẋd + K · (Xd − X))**

| Parámetro | Valor |
| --- | --- |
| Configuración inicial [°] | [0, −90, −90, 0, 90, 0] |
| Referencia cartesiana [m] | [0.5, 0.5, 0.5] |
| Velocidad deseada | [0, 0, 0] |
| Ganancia K | Identidad 3 × 3 |
| Horizonte y paso de salida | 35 s y 0.1 s |

MATLAB integra las velocidades articulares con `ode45`. RoboDK reproduce una muestra de cada diez y la configuración final mediante `MoveJ`.

[Ver la planificación del grabado](trayectorias.html)
