---
layout: default
title: 4. Cinemática inversa
nav_order: 5
---

# Cinemática inversa

La cinemática inversa calcula qué ángulos articulares debe adoptar el UR5 para que la punta de la fresa alcance una posición y una orientación determinadas. En [ci_ur5.m](ci_ur5.m) se resuelven dos poses respecto a la placa mediante **Levenberg–Marquardt**. La primera representa el corte en la letra I. La segunda representa una aproximación inclinada y permite evaluar el algoritmo con una orientación diferente.

## Poses de prueba

| Pose | Posición del TCP en Superficie [mm] | Orientación del TCP |
| --- | --- | --- |
| `I_C` | [−75, −25, −1] | Fresa perpendicular a la placa. R₁ = diag(1, −1, −1) |
| `Aproximacion` | [0, 0, 50] | Fresa inclinada 20° respecto a la orientación de corte. R₂ = R₁ · Rᵧ(20°) |

En la primera pose, el eje Z del TCP apunta hacia la placa y la coordenada Z sitúa la punta 1 mm por debajo de su cara superior. Para la segunda, el script compone R₁ con una rotación alrededor del eje Y local de la herramienta y sitúa el TCP 50 mm por encima de la superficie.

## Conversión del objetivo a la brida

El objetivo de cada pose se expresa en el marco **Superficie**. El cálculo de cinemática directa dentro del algoritmo llega hasta la brida, por lo que primero se transforma el objetivo a la base y luego se retira matemáticamente la transformación fija de la fresa. En el código, `EF` representa esa transformación.

```text
T_base_TCP_d   = T_base_Superficie · T_Superficie_TCP_d
T_base_brida_d = T_base_TCP_d · inv(EF)
```

## Levenberg–Marquardt

1. Reiniciar las dos poses con la misma semilla, **[36.4611, −135.0902, −84.4959, 39.5861, −36.4611, 90]°**, y un amortiguamiento inicial μ de 10⁻³.
2. Calcular la pose actual de la brida y su Jacobiano geométrico de 6 × 6. El error de posición es la diferencia entre la posición deseada y la actual. El error vectorial de orientación se obtiene de los productos cruzados entre los ejes actuales y deseados.
3. Proponer un incremento articular Δq con el sistema amortiguado. Si la configuración candidata reduce el error, aceptarla y dividir μ entre 10. Si el error no disminuye, conservar la configuración anterior y multiplicar μ por 10.
4. Terminar al alcanzar la tolerancia interna de 10⁻⁸ o el límite de 1 000 iteraciones. El script genera un error si la última configuración aceptada no cumple la tolerancia.

```text
e  = [e_posición; e_orientación]
(Jᵀ J + μ I₆) · Δq = Jᵀ e
q_candidata = q + Δq
```

## Comprobación de las dos orientaciones

Después de resolver cada pose, el script vuelve a calcular la cinemática directa, compone la transformación de la fresa y expresa el TCP alcanzado en el marco de la placa. Obtiene el error de posición como distancia entre ambas puntas y el error de orientación como el ángulo de la rotación relativa entre la orientación deseada y la alcanzada. Reporta esos errores en **mm y grados**, junto con los seis ángulos articulares, el número de iteraciones y el tiempo de cómputo.

En RoboDK, `setJoints` coloca el robot en cada configuración para visualizar la orientación obtenida. La secuencia de maquinado se genera en el apartado de [trayectorias](trayectorias.html).
