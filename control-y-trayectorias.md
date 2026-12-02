---
layout: default
title: 5. Control cinemático
nav_order: 6
---

# Control cinemático

## Control de posición del TCP

[cc_ur5.m](cc_ur5.m) calcula la posición de la punta de la fresa en el marco base y aplica realimentación cartesiana mediante la pseudoinversa de su Jacobiano lineal de 3 × 6.

```text
q̇ = pinv(J) · (Ẋd + K · (Xd − X))
```

| Parámetro | Valor |
| --- | --- |
| Configuración inicial [°] | [0, −90, −90, 0, 90, 0] |
| Referencia cartesiana en la base [m] | [0.5, 0.5, 0.5] |
| Velocidad deseada | [0, 0, 0] |
| Ganancia K | Identidad 3 × 3 |
| Horizonte y paso de salida de MATLAB | 35 s y 0.1 s |

MATLAB integra las velocidades articulares con `ode45` y almacena `t` y `q`. El script reproduce una muestra cada diez filas y envía también la configuración final a RoboDK mediante `MoveJ`. La integración modela la respuesta del TCP a un punto fijo.

[Ver la planificación del grabado](trayectorias.html)
