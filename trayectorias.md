---
layout: default
title: 6. Trayectorias
nav_order: 7
---

# Trayectorias

El script [t_ur5.m](t_ur5.m) convierte los objetivos del grabado definidos en [UR5.rdk](UR5.rdk) en referencias de posición y velocidad cartesianas a lo largo del tiempo. Combina **interpolación quíntica** para tramos entre dos puntos con **curvas paramétricas PCHIP** para seguir grupos de objetivos de las letras B, R y O.

## Organización de los objetivos

El recorrido se divide en siete grupos en el orden **I, B, E, E2, R1, R2 y O**. Cada grupo comienza en un punto sobre la superficie, desciende al primer punto de corte, recorre el trazo a profundidad constante y retira la fresa. Entre grupos, el traslado parte del punto de retirada y llega al punto de inicio del siguiente grupo.

Los objetivos se leen con sus poses absolutas y se convierten al marco de la placa mediante `H_superficie \ H_objetivo`. La traslación se convierte de milímetros a metros para el cálculo. Se verifica que cada objetivo tenga la orientación perpendicular **R = diag(1, −1, −1)**, que las transiciones comiencen y terminen a altura positiva y que la profundidad sea constante dentro de cada grupo de corte. En la estación final, el nombre del marco `Superficie ` incluye un espacio al final. El robot aparece como `UR5 - Maquinado IBERO` y la herramienta como `Est. herr: Fresa_IBERO`.

| Tramo | Planificación | Duración por tramo | Cantidad |
| --- | --- | ---: | ---: |
| Descenso y retirada | Quíntica entre dos objetivos | 2 s | 14 |
| Traslado entre grupos | Quíntica entre dos objetivos | 4 s | 6 |
| Corte recto en I, E, E2 y R2 | Quíntica entre objetivos consecutivos | 5 s | 6 |
| Corte en B, R1 y O | Curva paramétrica PCHIP y avance temporal quíntico | 15 s | 3 |

## Método 1. Polinomio quíntico

Para un tramo de duración T, se calcula el tiempo local τ a partir del inicio del tramo y se normaliza con **h = τ/T**. El polinomio define el avance **s** entre 0 y 1. En los extremos del tramo, la primera y la segunda derivada de s respecto al tiempo valen cero.

```text
s(h) = 10h³ − 15h⁴ + 6h⁵
ṡ    = (30h² − 60h³ + 30h⁴) / T
s̈    = (60h − 180h² + 120h³) / T²

Δp = p_final − p_inicial
p(t) = p_inicial + Δp · s
v(t) = Δp · ṡ
a(t) = Δp · s̈
```

Con esta expresión, el TCP recorre el segmento que une los dos objetivos con un perfil de velocidad que arranca y termina en cero. Se aplica tanto a los trazos rectos como a los movimientos de entrada, salida y traslado.

## Método 2. Curvas paramétricas

Para cada grupo de corte curvo se eliminan los puntos consecutivos repetidos. Se calcula la longitud de cuerda acumulada sumando las distancias entre objetivos vecinos y se divide entre la longitud acumulada total para que el parámetro **u** quede entre 0 y 1. Con `pchip` se interpola cada coordenada respecto a ese mismo parámetro. Así se obtiene una curva espacial **C(u) = [Cx(u), Cy(u), Cz(u)]** que pasa por los objetivos del trazo.

El quíntico establece cómo se recorre la curva en el tiempo al evaluar **u = s(t)**. La regla de la cadena relaciona las derivadas de la curva con las del avance temporal.

```text
p(t) = C(s)
v(t) = C′(s) · ṡ
a(t) = C″(s) · ṡ² + C′(s) · s̈
```

## Muestreo y simulación

Los **66 objetivos** generan **29 tramos** con un horizonte planificado de **127 s**. El intervalo de **0.1 s** da **1 271 muestras**, incluidos el inicio y el final. La gráfica de MATLAB muestra la posición y la velocidad deseadas por eje. Aunque la función calcula derivadas analíticas dentro de cada tramo, la aceleración que se grafica se obtiene con `gradient` aplicado a la velocidad muestreada.

En RoboDK, el script selecciona el marco y la herramienta, convierte las posiciones calculadas a milímetros y mantiene la orientación de corte. Llega a la primera pose con `MoveJ` y envía las siguientes con `MoveL`. Los 127 s describen la referencia de MATLAB. La velocidad de reproducción de los movimientos depende de la configuración de RoboDK.

[Ver los perfiles cartesianos y la grabación en RoboDK](resultados.html)
