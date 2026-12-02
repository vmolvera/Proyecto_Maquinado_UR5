# Cinemática inversa geométrica y trayectorias del fresado IBERO

## Ejecución

Coloca `cinematica_inversa_IBERO.m` y `objetivos_IBERO.csv` en la misma carpeta. En MATLAB, abre esa carpeta o añádela al Path.

```matlab
resultados = cinematica_inversa_IBERO();
```

MATLAB imprime las dos matrices de rotación, los seis ángulos de cada orientación y los errores de verificación. La figura compara los trazos y la rapidez de las dos planificaciones. `resultados.quintico` y `resultados.parametricas` contienen el tiempo, las posiciones de la punta de la fresa respecto a la superficie, la rapidez y los ángulos articulares.

Para animar cada resultado, abre **UR5_Grabado_IBERO.rdk** en RoboDK y ejecuta la llamada correspondiente en MATLAB.

```matlab
cinematica_inversa_IBERO('orientaciones');
cinematica_inversa_IBERO('quintico');
cinematica_inversa_IBERO('parametricas');
```

## Dos orientaciones por el método geométrico

El programa conserva los parámetros DH del UR5 y la transformación de la fresa de tu cinemática directa. Primero refiere el objetivo a la base del robot y luego calcula la pose que debe alcanzar la brida.

```text
T_base_TCP = T_base_Superficie · T_Superficie_TCP
T_base_6   = T_base_TCP · inv(T_6_TCP)
```

Las dos poses mantienen la punta de la fresa en **Aproximacion**, a [0, 0, 50] mm de la superficie, equivalentes a [550, 100, −44.4] mm respecto a la base.

| Orientación | Matriz respecto a Superficie | Aplicación |
| --- | --- | --- |
| R1 | diag(1, −1, −1) | Fresa perpendicular durante el grabado |
| R2 | R1 · Ry(20°) | Demostración de la segunda orientación fuera del material |

El método geométrico evalúa las ramas de hombro, muñeca y codo. Comprueba cada candidata mediante cinemática directa y elige la solución más cercana a la referencia articular.

## Dos planificaciones para el grabado

| Método | Aplicación |
| --- | --- |
| **Polinomio quíntico** | Todos los tramos de la ruta original. Entre cada par de objetivos se interpola la posición con s(u) = 10u³ − 15u⁴ + 6u⁵. Cada tramo empieza y termina con velocidad y aceleración cero. |
| **Curvas paramétricas** | Los dos arcos de B, el arco de R y el contorno de O. Se calculan x(s), y(s) y z(s) con interpolación cúbica por partes (PCHIP) a partir de los objetivos de RoboDK. El parámetro s se define con la distancia acumulada entre esos objetivos. |

La segunda planificación conserva los tramos rectos, las entradas y las retiradas del método quíntico. Las curvas pasan por los objetivos de la estación, mantienen Z = −1 mm y modifican el recorrido entre objetivos para suavizar los contornos. Los tres archivos pueden viajar juntos en el ZIP. La animación usa las articulaciones geométricas calculadas. La visualización del surco sigue a cargo de la rutina de la estación original.

Los errores que imprime MATLAB se refieren al modelo DH nominal. La opción de animación contrasta la referencia, la herramienta y tres poses con el modelo de RoboDK antes de reproducir.
