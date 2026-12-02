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

## Posición inicial y respuesta esperada

La [cinemática directa](cinematica-directa.html) da una posición inicial del TCP de **[0.56255, −0.38775, 0.608809] m** respecto a la base. Al restarla de la referencia se obtiene **e(0) = [−0.06255, 0.88775, −0.108809] m**. La corrección inicial apunta hacia X negativa, Y positiva y Z negativa. El mayor desplazamiento requerido está en el eje Y.

Con las tres ganancias iguales a 1 s⁻¹, el modelo ideal con rango completo predice **e(t) = e(0) · exp(−t)**, con t expresado en segundos. La norma del error parte de 0.897 m y sería aproximadamente 0.330 m al segundo y 0.006 m a los cinco segundos. Estos valores se calculan con la expresión teórica. Para obtener el error numérico de la integración es necesario evaluar las configuraciones que devuelve MATLAB.

## Integración y reproducción

1. Convertir la configuración inicial a radianes e integrar la ecuación de velocidades articulares con `ode45`.
2. En cada evaluación, recalcular la posición y el Jacobiano a partir de los ángulos de ese instante. Aplicar la ley de control para que el integrador obtenga la siguiente configuración.
3. Leer las configuraciones de la matriz `q` devuelta por MATLAB. El script toma una de cada diez filas, convierte los ángulos a grados y envía cada muestra a RoboDK con `MoveJ`. También envía explícitamente la configuración final.

El intervalo de 0.1 s espacia las muestras de salida de MATLAB. Dentro de la integración, `ode45` adapta su paso. Los tiempos de reproducción de `MoveJ` en RoboDK dependen de los movimientos articulares que ejecuta la estación.

## Cómo evaluar el error

Con cada fila de `q` se puede recalcular la posición del TCP y compararla con los **0.5 m** de referencia en cada eje. Una gráfica de X, Y y Z frente al tiempo permite observar cómo se aproxima cada coordenada a su objetivo. La norma **‖Xd − X‖** resume la distancia al punto deseado y su valor final indica qué tan cerca terminó la punta de la fresa. Para interpretar esa curva, la referencia exponencial es válida mientras el Jacobiano lineal conserve rango tres.

[Ver la planificación del grabado](trayectorias.html)
