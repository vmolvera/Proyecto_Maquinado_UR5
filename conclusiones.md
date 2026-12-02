---
layout: default
title: 9. Conclusiones
nav_order: 10
---

# Conclusiones

El proyecto integró el modelo cinemático del UR5 con la planificación del grabado de las letras **IBERO** y la reproducción del recorrido en RoboDK. Definir los trazos en el marco de la placa permitió describir el movimiento de la fresa respecto a la pieza. Así, los objetivos geométricos de las letras se pudieron convertir en referencias cartesianas para la simulación.

La incorporación de la transformación fija de la fresa al modelo Denavit–Hartenberg permitió calcular la pose de la punta a partir de los ángulos articulares. El ejemplo de cinemática directa muestra que una misma configuración del UR5 produce posiciones distintas para la brida y el TCP. Esta distinción es importante en el grabado, porque la trayectoria y la profundidad de corte se definen en la punta de la fresa.

La cinemática inversa permitió abordar dos poses con orientaciones diferentes mediante el mismo algoritmo de Levenberg–Marquardt. La pose de corte coloca la fresa perpendicular a la placa y la pose de aproximación la inclina 20° respecto a esa orientación. Al reconstruir la pose del TCP mediante cinemática directa, el procedimiento permite comprobar por separado la distancia al punto deseado y la diferencia angular de la fresa. Por su parte, el control cinemático aplicó el Jacobiano lineal a una tarea de posicionamiento en un punto fijo, donde el error cartesiano se traduce en velocidades articulares.

La combinación del polinomio quíntico con curvas paramétricas PCHIP permitió adaptar la planificación a la geometría del grabado. El quíntico enlaza objetivos en los tramos rectos y en los cambios de altura, con velocidad y aceleración deseadas nulas en los extremos de cada tramo. Las curvas paramétricas definen los trazos de B, R y O a partir de varios objetivos, y el perfil quíntico determina el avance temporal sobre esas curvas. Con ambos métodos se organizaron los **66 objetivos en 29 tramos**, con **127 s de tiempo planificado**.

Los [resultados](resultados.html) reúnen dos evidencias del proyecto. Los perfiles de MATLAB permiten relacionar los desplazamientos en X e Y con el trazo sobre la placa, y los cambios en Z con el descenso y la retirada de la herramienta. La grabación de RoboDK permite observar esa secuencia en la estación virtual. El portafolio muestra así el proceso completo, desde la definición de las letras sobre la pieza hasta la simulación del movimiento del UR5.
