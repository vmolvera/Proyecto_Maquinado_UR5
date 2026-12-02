---
layout: default
title: 4. Cinemática inversa
nav_order: 5
---

# Cinemática inversa

[ci_ur5.m](ci_ur5.m) calcula la configuración articular para dos poses de la fresa mediante **Levenberg–Marquardt**. Convierte primero el objetivo del TCP del marco **Superficie** al marco base y, mediante la transformación fija de la herramienta, obtiene la pose deseada de la brida.

```text
T_base_TCP_d   = T_base_Superficie · T_Superficie_TCP_d
T_base_brida_d = T_base_TCP_d · inv(T_brida_TCP)
```

## Poses evaluadas

| Pose | TCP en Superficie [mm] | Orientación de la fresa |
| --- | --- | --- |
| `I_C` | [−75, −25, −1] | Perpendicular a la placa, con R₁ = diag(1, −1, −1) |
| `Aproximacion` | [0, 0, 50] | R₂ = R₁ · Rᵧ(20°) |

## Método numérico y verificación

Cada pose parte de la misma semilla articular con amortiguamiento inicial de 10⁻³. El algoritmo combina los errores de posición y orientación de la brida con su Jacobiano geométrico de 6 × 6. Divide el amortiguamiento entre 10 si el paso reduce el error y lo multiplica por 10 si se rechaza el paso. El cálculo usa una tolerancia de 10⁻⁸ y un máximo de 1 000 iteraciones.

Para cada configuración obtenida, el script vuelve a calcular el TCP en el marco de la placa. Reporta los seis ángulos articulares, el número de iteraciones, el tiempo de cálculo y los errores de posición y orientación en mm y grados. En RoboDK muestra las dos configuraciones con `setJoints`.
