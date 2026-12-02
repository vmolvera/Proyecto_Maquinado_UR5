---
layout: default
title: 4. Cinemática inversa
nav_order: 5
---

# Cinemática inversa

[ci_ur5.m](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/ci_ur5.m) calcula las configuraciones articulares de dos poses mediante **Levenberg–Marquardt**. Convierte el objetivo del TCP desde el marco Superficie al marco base y elimina la transformación fija de la fresa para obtener el objetivo de la brida.

| Pose | TCP en Superficie [mm] | Orientación |
| --- | --- | --- |
| I_C | [−75, −25, −1] | R₁ = diag(1, −1, −1), perpendicular a la placa |
| Aproximacion | [0, 0, 50] | R₂ = R₁ · Rᵧ(20°) |

Cada pose usa la misma semilla articular, el Jacobiano geométrico de la brida, un amortiguamiento inicial de 10⁻³, una tolerancia de 10⁻⁸ y un límite de 1 000 iteraciones. El método reduce el amortiguamiento cuando el paso mejora el error y lo aumenta cuando lo rechaza. El script reconstruye el TCP para obtener el error de posición en mm y el de orientación en grados.
