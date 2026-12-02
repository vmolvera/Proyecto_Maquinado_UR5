---
layout: default
title: 6. Trayectorias
nav_order: 7
---

# Trayectorias

## Planificación del grabado

El recorrido IBERO se planifica por separado con los objetivos de la estación. Para cada muestra cartesiana se calcula la configuración articular mediante cinemática inversa geométrica.

| Método | Aplicación |
| --- | --- |
| Interpolación quíntica | Interpola cada par de objetivos consecutivos con s(u) = 10u³ − 15u⁴ + 6u⁵. Cada tramo tiene velocidad y aceleración nulas en sus extremos. |
| Curvas paramétricas | Usa PCHIP para interpolar los arcos de B y R y el contorno de O. El parámetro es la distancia acumulada entre objetivos. Mantiene la interpolación quíntica en las rectas, entradas y retiradas. |

Durante el corte, los objetivos se ubican a **Z = −1 mm** en el marco **Superficie**. MATLAB grafica el recorrido y la rapidez de ambas planificaciones.
