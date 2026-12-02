---
layout: default
title: 3. Cinemática directa
nav_order: 4
---

# Cinemática directa

Se utiliza el convenio estándar de Denavit–Hartenberg. Cada transformación aplica la rotación articular alrededor de Z, la traslación en Z, la traslación en X y la rotación en X, en ese orden. El producto de las seis matrices proporciona la pose de la brida respecto a la base.

## Parámetros del UR5

| Articulación | a [m] | d [m] | α [rad] |
| --- | ---: | ---: | ---: |
| 1 | 0 | 0.089159 | π/2 |
| 2 | −0.425 | 0 | 0 |
| 3 | −0.39225 | 0 | 0 |
| 4 | 0 | 0.10915 | π/2 |
| 5 | 0 | 0.09465 | −π/2 |
| 6 | 0 | 0.0823 | 0 |

## Pose de la fresa

La estación define un desplazamiento del TCP respecto a la brida de **[278.6, 0, 88] mm** y una rotación de **90° alrededor de Y**. El cálculo compone la pose de la brida con la de la herramienta y después expresa el resultado en el marco de la placa.

```text
T_base_TCP        = T_base_6 · T_6_TCP
T_Superficie_TCP  = inv(T_base_Superficie) · T_base_TCP
```

## Jacobiano geométrico

El script obtiene el bloque lineal derivando la posición de la brida respecto a las seis articulaciones. El bloque angular reúne los ejes Z del marco anterior a cada articulación. Su combinación da un Jacobiano de 6 × 6.

El script [cd2_ur5.m](cd2_ur5.m) calcula la brida y el Jacobiano de forma simbólica. Sus campos opcionales admiten las matrices de herramienta y placa para comparar el TCP con un objetivo de RoboDK. La cinemática inversa ya incorpora esas matrices con las traslaciones en metros.
