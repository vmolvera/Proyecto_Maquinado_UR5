---
layout: default
title: 5. Control cinemático
nav_order: 6
---

# Control cinemático

El objetivo de esta prueba es llevar la punta de la fresa a **un punto cartesiano fijo**. El script [cc_ur5.m](cc_ur5.m) calcula las velocidades articulares necesarias a partir del error entre la posición actual del TCP y la posición deseada. La realimentación se aplica a las coordenadas X, Y y Z del TCP en el marco base del UR5.

## Modelo y ley de control

En cada evaluación de la función `cc_UR5`, el vector de ángulos se usa para obtener la posición actual `X` mediante cinemática directa y el Jacobiano lineal `Jl` de 3 × 6. El Jacobiano relaciona las seis velocidades articulares con las tres componentes de velocidad cartesiana. Su pseudoinversa de Moore–Penrose convierte la corrección cartesiana en una velocidad para cada articulación.

```text
e = Xd − X
v_comando = Ẋd + K · e
q̇ = pinv(Jl) · v_comando
```

`Xd` es la posición de referencia, `Ẋd` es su velocidad y `K` fija la ganancia en cada eje. Como el punto es fijo, `Ẋd` vale cero. La corrección disminuye conforme baja el error de posición. En el modelo ideal, si el Jacobiano lineal tiene rango completo, la ley anterior produce la dinámica de error **ė = −K · e**. El controlador usa tres componentes de posición y deja libre la orientación.

## Condiciones de la prueba

| Parámetro | Valor |
| --- | --- |
| Configuración inicial [°] | [0, −90, −90, 0, 90, 0] |
| Referencia cartesiana respecto a la base [m] | [0.5, 0.5, 0.5] |
| Velocidad de referencia [m/s] | [0, 0, 0] |
| Ganancia K | diag(1, 1, 1) |
| Horizonte de integración | 0 a 35 s |
| Intervalo de salida de MATLAB | 0.1 s |

## Integración y reproducción

1. Convertir la configuración inicial a radianes e integrar la ecuación de velocidades articulares con `ode45`.
2. En cada evaluación, recalcular la posición y el Jacobiano a partir de los ángulos de ese instante. Aplicar la ley de control para que el integrador obtenga la siguiente configuración.
3. Leer las configuraciones de la matriz `q` devuelta por MATLAB. El script toma una de cada diez filas, convierte los ángulos a grados y envía cada muestra a RoboDK con `MoveJ`. También envía explícitamente la configuración final.

La respuesta puede evaluarse calculando X a partir de las configuraciones guardadas y comparando cada coordenada con 0.5 m. La norma de la diferencia al final de la simulación cuantifica qué tan cerca quedó la punta del punto deseado. El intervalo de salida corresponde a la integración en MATLAB. La reproducción en RoboDK se realiza con movimientos articulares sucesivos.

[Ver la planificación del grabado](trayectorias.html)
