---
layout: default
title: 3. Cinemática directa
nav_order: 4
---

# Cinemática directa

La cinemática directa calcula la posición y la orientación de la fresa a partir de los seis ángulos articulares del UR5. Para el grabado, el punto de interés es el **punto central de la herramienta (TCP)**, situado en la punta de la fresa. Como la fresa está montada con un desplazamiento y una rotación respecto a la brida, calcular la pose de la brida es el primer paso para ubicar el punto que recorre el trazo.

## Modelo Denavit–Hartenberg

El script [cd_ur5.m](cd_ur5.m) usa la convención estándar de Denavit–Hartenberg y declara simbólicamente las seis variables articulares. Para cada eslabón, θᵢ es la rotación de la articulación, dᵢ el desplazamiento sobre el eje Z anterior, aᵢ el desplazamiento sobre el eje X local y αᵢ el giro alrededor de ese eje X. Las longitudes del modelo se expresan en metros y los ángulos en radianes.

| Articulación | a [m] | d [m] | α [rad] |
| --- | ---: | ---: | ---: |
| 1 | 0 | 0.089159 | π/2 |
| 2 | −0.425 | 0 | 0 |
| 3 | −0.39225 | 0 | 0 |
| 4 | 0 | 0.10915 | π/2 |
| 5 | 0 | 0.09465 | −π/2 |
| 6 | 0 | 0.0823 | 0 |

```text
Aᵢ = RotZ(θᵢ) · TrasZ(dᵢ) · TrasX(aᵢ) · RotX(αᵢ)

     [ cos θᵢ   −sin θᵢ cos αᵢ    sin θᵢ sin αᵢ    aᵢ cos θᵢ ]
Aᵢ = [ sin θᵢ    cos θᵢ cos αᵢ   −cos θᵢ sin αᵢ    aᵢ sin θᵢ ]
     [   0          sin αᵢ            cos αᵢ             dᵢ    ]
     [   0             0                 0               1     ]
```

El producto ordenado de las seis transformaciones expresa la brida en el marco base. Las tres primeras filas de la última columna contienen la posición y el bloque superior izquierdo de 3 × 3 contiene la orientación.

## De la brida a la punta de la fresa

La transformación fija de la herramienta, denominada `T67` en MATLAB, gira 90° alrededor de Y y desplaza el TCP **[278.6, 0, 88] mm** en los ejes de la brida. Se multiplica a la derecha para que el desplazamiento de la fresa se oriente junto con la brida.

```text
T_base_brida = A₁ · A₂ · A₃ · A₄ · A₅ · A₆
CD_UR5       = T_base_brida · T67
T_placa_TCP  = inv(T_base_placa) · CD_UR5
```

`CD_UR5` describe el TCP respecto a la base. El script extrae de esta matriz las expresiones de X, Y y Z. Para comparar con objetivos definidos sobre la placa se expresa el TCP en el marco **Superficie**, como se hace al comprobar las soluciones de [cinemática inversa](cinematica-inversa.html).

## Jacobiano geométrico del TCP

El Jacobiano traduce velocidades articulares en velocidad lineal y angular de la herramienta. MATLAB obtiene el bloque lineal `Jl` derivando X, Y y Z respecto a los seis ángulos. Para el bloque angular `Jw`, usa los ejes Z de los seis marcos previos a las articulaciones, expresados en la base.

```text
Jl = ∂p_TCP / ∂q          Jw = [z₀  z₁  z₂  z₃  z₄  z₅]
v_TCP = Jl · q̇            ω_TCP = Jw · q̇
J = [Jl; Jw]             dimensión de J: 6 × 6
```

El [control cinemático](control-y-trayectorias.html) utiliza el bloque lineal para llevar el TCP a una posición cartesiana.

## Ejemplo de evaluación numérica

Al evaluar el modelo para **q = [0, −90, −90, 0, 90, 0]°**, la posición de la brida respecto a la base es **[474.55, −109.15, 608.809] mm** y la del TCP es **[562.55, −387.75, 608.809] mm**. Ambas corresponden a la misma configuración del robot. La diferencia muestra el efecto del montaje de la fresa. Para comprobar el modelo en RoboDK se puede usar esa misma configuración, seleccionar la fresa y comparar las posiciones en el mismo marco y con las mismas unidades.
