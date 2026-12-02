---
layout: default
title: 4. Cinemática inversa
nav_order: 5
---

# Cinemática inversa

La entrada es la pose deseada de la fresa en el marco **Superficie**. El algoritmo transforma esa pose a la base y retira la transformación de la herramienta para determinar la pose requerida de la brida.

```text
T_base_TCP = T_base_Superficie · T_Superficie_TCP
T_base_6   = T_base_TCP · inv(T_6_TCP)
```

## Solución geométrica

El método evalúa hasta ocho combinaciones de hombro, muñeca y codo. Verifica las candidatas con la cinemática directa y elige la configuración válida más cercana a la referencia articular. Al avanzar por el recorrido, la solución de la muestra anterior sirve de referencia.

## Prueba de dos orientaciones

Ambas orientaciones se calculan en **Aproximacion**, a [0, 0, 50] mm en **Superficie** y [550, 100, −44.4] mm en la base.

| Orientación | Rotación respecto a Superficie | Uso |
| --- | --- | --- |
| R₁ | diag(1, −1, −1) | Fresa perpendicular a la placa |
| R₂ | R₁ · Rᵧ(20°) | Prueba de inclinación con la punta en el mismo punto |

[cinematica_inversa_IBERO.m](cinematica_inversa_IBERO.m) devuelve los ángulos articulares junto con el error de posición en milímetros y el error de orientación en grados. Ambos errores comparan las poses reconstruidas con el modelo DH nominal.
