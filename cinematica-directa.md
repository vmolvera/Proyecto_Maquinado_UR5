---
layout: default
title: 3. Cinemática directa
nav_order: 4
---

# Cinemática directa

[cd_ur5.m](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/cd_ur5.m) aplica el convenio estándar de Denavit–Hartenberg. El producto de las seis transformaciones articulares da la pose de la brida en la base del UR5. Para calcular la pose del TCP, se agrega la transformación fija de la fresa.

| Articulación | a [m] | d [m] | α [rad] |
| --- | ---: | ---: | ---: |
| 1 | 0 | 0.089159 | π/2 |
| 2 | −0.425 | 0 | 0 |
| 3 | −0.39225 | 0 | 0 |
| 4 | 0 | 0.10915 | π/2 |
| 5 | 0 | 0.09465 | −π/2 |
| 6 | 0 | 0.0823 | 0 |

La herramienta tiene un desplazamiento de [278.6, 0, 88] mm y una rotación de 90° alrededor de Y respecto de la brida. Para expresar la pose del TCP en el marco de la placa se premultiplica la pose en la base por la inversa de la transformación del marco Superficie.

El Jacobiano geométrico del TCP es de 6 × 6. Su bloque lineal se obtiene derivando la posición de la punta respecto a las seis articulaciones. El bloque angular contiene los ejes Z de los marcos que preceden a cada articulación, expresados en la base.
