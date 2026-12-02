---
layout: default
title: 8. Código fuente
nav_order: 9
---

# Código fuente

[Descargar la entrega final v1.0.0](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/Proyecto_Maquinado_UR5_Final.zip){: .btn .btn-primary }

| Archivo final | Función |
| --- | --- |
| [cd_ur5.m](cd_ur5.m) | Cinemática directa simbólica y Jacobiano geométrico del TCP |
| [ci_ur5.m](ci_ur5.m) | Cinemática inversa por Levenberg–Marquardt para `I_C` y `Aproximacion` |
| [cc_ur5.m](cc_ur5.m) | Control cinemático de posición del TCP e integración con `ode45` |
| [t_ur5.m](t_ur5.m) | Planificación del grabado, gráficas cartesianas y reproducción en RoboDK |
| [UR5.rdk](UR5.rdk) | Estación final de RoboDK con el UR5, la herramienta y los objetivos |

## Ejecución en MATLAB y RoboDK

`cd_ur5` requiere Symbolic Math Toolbox. Para ejecutar `ci_ur5`, `cc_ur5` o `t_ur5`, abre `UR5.rdk`, agrega la API de RoboDK al Path de MATLAB y selecciona el modo de simulación en RoboDK. Ejecuta cada script por separado. Cada uno inicia limpiando el espacio de trabajo.

[Consultar las evidencias de ejecución](resultados.html)
