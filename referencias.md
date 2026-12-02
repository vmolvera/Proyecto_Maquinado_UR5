---
layout: default
title: 10. Referencias
nav_order: 11
---

# Referencias

## Modelo cinemático y métodos numéricos

1. Denavit, J. y Hartenberg, R. S. (1955). «A Kinematic Notation for Lower-Pair Mechanisms Based on Matrices». *Journal of Applied Mechanics*, 22(2), 215–221. Artículo original sobre la representación matricial de mecanismos empleada en la cinemática directa del UR5. [DOI 10.1115/1.4011045](https://doi.org/10.1115/1.4011045)
2. Universal Robots. (s. f.). *DH Parameters for Calculations of Kinematics and Dynamics*. Tabla del fabricante para verificar los parámetros geométricos del UR5 utilizados en MATLAB. [Parámetros DH del UR5](https://www.universal-robots.com/articles/ur/application-installation/dh-parameters-for-calculations-of-kinematics-and-dynamics/)
3. Lynch, K. M. y Park, F. C. (2017). *Modern Robotics: Mechanics, Planning, and Control*. Cambridge University Press. El capítulo 5 desarrolla el Jacobiano de los manipuladores, el 9 presenta el escalamiento temporal de trayectorias mediante polinomios de quinto grado y el 11 aborda el control de movimiento. [Recursos del libro](https://modernrobotics.northwestern.edu/) · [Trayectorias punto a punto](https://modernrobotics.northwestern.edu/nu-gm-book-resource/9-1-and-9-2-point-to-point-trajectories-part-2-of-2/)
4. Madsen, K., Nielsen, H. B. y Tingleff, O. (2004). *Methods for Non-Linear Least Squares Problems*, 2.ª ed. Technical University of Denmark. La sección 3.2 describe el amortiguamiento de Levenberg–Marquardt, empleado para resolver las dos poses de cinemática inversa. [Documento de la universidad](https://www2.imm.dtu.dk/pubdb/edoc/imm3215.pdf)

## Documentación de MATLAB y RoboDK

5. MathWorks. (s. f.). *pinv* y *ode45*. Referencias de la pseudoinversa de Moore–Penrose y del integrador empleado para obtener las configuraciones articulares en el control cinemático. [pinv](https://www.mathworks.com/help/matlab/ref/pinv.html) · [ode45](https://www.mathworks.com/help/matlab/ref/ode45.html)
6. MathWorks. (s. f.). *pchip*. Documentación de la interpolación cúbica de Hermite por tramos que se aplica a las coordenadas de los trazos de B, R y O. [pchip](https://www.mathworks.com/help/matlab/ref/pchip.html)
7. RoboDK. (s. f.). *MATLAB API*. Documentación de la interfaz que conecta los scripts con la estación de simulación mediante `Robolink`. [API de RoboDK para MATLAB](https://robodk.com/doc/en/RoboDK-API-MATLAB-API.html)

## Material del proyecto

8. Universidad Iberoamericana Ciudad de México. (2026). [Consigna del proyecto final de Robótica]. Material de clase compartido por el profesor. Establece el control para un punto cartesiano, la resolución de dos orientaciones y el uso de un polinomio quíntico junto con un segundo método de planificación.
9. Olvera de la Cruz, V. M. (2026). *Maquinado con un robot UR5*. Repositorio del proyecto final de Robótica. Incluye los scripts de MATLAB, la estación de RoboDK y las evidencias de la simulación. [Código fuente](codigo-fuente.html) · [Resultados](resultados.html)
