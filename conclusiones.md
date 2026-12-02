---
layout: default
title: 9. Conclusiones
nav_order: 10
---

# Conclusiones

El modelo DH del UR5 incorpora la transformación fija de la fresa. Esto permite obtener la pose de la punta y su Jacobiano para el control cartesiano de posición.

La cinemática inversa numérica resuelve dos poses distintas en el marco Superficie. El método de Levenberg–Marquardt obtiene la configuración de la brida y el cálculo reconstruye la pose del TCP para cuantificar sus errores de posición y orientación.

La planificación combina perfiles quínticos con interpolación PCHIP en un único recorrido. La gráfica de MATLAB documenta los perfiles deseados durante los 127 s planificados. La grabación de RoboDK permite observar la aproximación, el corte y la retirada de la herramienta. Para evaluar el error de seguimiento se requiere registrar el TCP durante la ejecución.
