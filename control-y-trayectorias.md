---
layout: default
title: 5. Control cinemático y trayectorias
nav_order: 6
---

# Control cinemático y trayectorias

## Control de posición

Los scripts de control usan la pseudoinversa del Jacobiano de posición de 3 × 6. El término de realimentación depende de la diferencia entre la posición deseada y la posición calculada por cinemática directa.

```text
q̇ = pinv(J) · (Ẋd + K · (Xd − X))
```

Los dos casos prueban un objetivo fijo **Xd = [0.5, 0.5, 0.5] m** con ganancia identidad y velocidad deseada nula. MATLAB integra la ecuación con `ode45`. Un script usa la posición de la brida y el otro incorpora el desplazamiento de la fresa para controlar el TCP.

## Planificación del grabado

El recorrido IBERO se planifica por separado con los objetivos de la estación. Para cada muestra cartesiana se calcula la configuración articular mediante cinemática inversa geométrica.

| Método | Aplicación |
| --- | --- |
| Interpolación quíntica | Interpola cada par de objetivos consecutivos con s(u) = 10u³ − 15u⁴ + 6u⁵. Cada tramo tiene velocidad y aceleración nulas en sus extremos. |
| Curvas paramétricas | Usa PCHIP para interpolar los arcos de B y R y el contorno de O. El parámetro es la distancia acumulada entre objetivos. Mantiene la interpolación quíntica en las rectas, entradas y retiradas. |

Durante el corte, los objetivos se ubican a **Z = −1 mm** en el marco **Superficie**. MATLAB grafica el recorrido y la rapidez de ambas planificaciones.
