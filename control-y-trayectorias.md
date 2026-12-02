---
layout: default
title: 5. Control cinemático
nav_order: 6
---

# Control cinemático

## Control de posición

Los scripts de control usan la pseudoinversa del Jacobiano de posición de 3 × 6. El término de realimentación depende de la diferencia entre la posición deseada y la posición calculada por cinemática directa.

```text
q̇ = pinv(J) · (Ẋd + K · (Xd − X))
```

Los dos casos prueban un objetivo fijo **Xd = [0.5, 0.5, 0.5] m** con ganancia identidad y velocidad deseada nula. MATLAB integra la ecuación con `ode45`. Un script usa la posición de la brida y el otro incorpora el desplazamiento de la fresa para controlar el TCP.

[Ver la planificación del grabado](trayectorias.html)
