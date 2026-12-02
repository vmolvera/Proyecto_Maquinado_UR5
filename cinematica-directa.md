---
layout: default
title: 3. Cinemática directa
nav_order: 4
---

# Cinemática directa

Se utiliza el convenio estándar de Denavit–Hartenberg. Cada transformación aplica la rotación articular alrededor de Z, la traslación en Z, la traslación en X y la rotación en X, en ese orden. El producto de las seis matrices articulares proporciona la pose de la brida respecto a la base. El script agrega la transformación fija de la fresa para obtener la pose del TCP.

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

## Jacobiano geométrico del TCP

El bloque lineal se obtiene derivando las tres coordenadas de la punta respecto a las seis articulaciones. El bloque angular contiene los ejes Z de los marcos anteriores a cada articulación, expresados en la base. Ambos bloques forman el Jacobiano geométrico de 6 × 6.

[cd_ur5.m](cd_ur5.m) desarrolla simbólicamente la matriz `CD_UR5` y el Jacobiano `J` con Symbolic Math Toolbox. Las coordenadas que imprime corresponden al TCP respecto a la base, en metros. Para una comprobación numérica se sustituyen seis ángulos en radianes y se compara la pose con la de RoboDK en el mismo marco.
