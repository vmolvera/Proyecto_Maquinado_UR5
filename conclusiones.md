---
layout: default
title: 9. Conclusiones
nav_order: 10
---

# Conclusiones

El modelo DH del UR5 incorpora la transformación fija de la fresa. Así se obtiene la pose del TCP y se deriva su Jacobiano para el control cartesiano de posición.

La cinemática inversa numérica plantea dos casos con objetivos distintos en el marco **Superficie**. El cálculo resuelve la pose de la brida mediante Levenberg–Marquardt y reconstruye la pose del TCP para cuantificar el error de posición y orientación.

La planificación integra el perfil quíntico y la interpolación paramétrica en un único recorrido. Los perfiles de posición, velocidad y aceleración permiten examinar las transiciones entre grupos, mientras que RoboDK permite observar la secuencia de aproximación, corte y retirada.

La gráfica de MATLAB documenta los perfiles deseados de la fresa a lo largo de los 127 s planificados. La grabación de RoboDK muestra el movimiento sobre la placa y complementa la visualización geométrica del surco. Estas evidencias permiten revisar la planificación y su reproducción en simulación. La evaluación del error de seguimiento requiere un registro del TCP durante la ejecución.
