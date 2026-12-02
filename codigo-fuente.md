---
layout: default
title: 8. Código fuente
nav_order: 9
---

# Código fuente

[Descargar el proyecto completo](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/Proyecto_Maquinado_UR5_Final.zip){: .btn .btn-primary }

| Archivo | Función |
| --- | --- |
| [cd_ur5.m](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/cd_ur5.m) | Cinemática directa simbólica y Jacobiano geométrico del TCP |
| [ci_ur5.m](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/ci_ur5.m) | Cinemática inversa por Levenberg–Marquardt para las poses I_C y Aproximacion |
| [cc_ur5.m](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/cc_ur5.m) | Control cinemático del TCP e integración con ode45 |
| [t_ur5.m](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/t_ur5.m) | Planificación del grabado, referencias cartesianas y reproducción en RoboDK |
| [UR5.rdk](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/UR5.rdk) | Estación final con el UR5, la fresa, la placa y los objetivos |

## Ejecución en MATLAB y RoboDK

`cd_ur5` requiere Symbolic Math Toolbox. Para ejecutar `ci_ur5`, `cc_ur5` o `t_ur5`, abre `UR5.rdk`, agrega la API de RoboDK al Path de MATLAB y selecciona el modo de simulación en RoboDK. Ejecuta cada script por separado.

[Consultar las evidencias de ejecución](resultados.html)
