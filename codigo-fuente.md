---
layout: default
title: 8. Código fuente
nav_order: 9
---

# Código fuente

## Scripts de MATLAB

| Etapa | Archivo | Qué calcula o ejecuta |
| --- | --- | --- |
| [Cinemática directa](cinematica-directa.html) | [`cd_ur5.m`](cd_ur5.m) | Obtiene la pose simbólica de la fresa y el Jacobiano geométrico del TCP. |
| [Cinemática inversa](cinematica-inversa.html) | [`ci_ur5.m`](ci_ur5.m) | Resuelve con Levenberg–Marquardt las poses `I_C` y `Aproximacion`. Reporta los errores de posición y orientación y muestra ambas configuraciones en RoboDK. |
| [Control cinemático](control-y-trayectorias.html) | [`cc_ur5.m`](cc_ur5.m) | Integra con `ode45` las velocidades articulares para llevar el TCP a un punto cartesiano fijo. |
| [Trayectorias](trayectorias.html) | [`t_ur5.m`](t_ur5.m) | Planifica el grabado con polinomios quínticos y curvas paramétricas, genera las gráficas cartesianas y reproduce el recorrido en RoboDK. |

## Estación de RoboDK

[`UR5.rdk`](UR5.rdk) contiene el robot, la fresa, la placa, el marco de referencia y los objetivos del grabado.

## Ejecución

1. Guarda el script que quieras ejecutar en una carpeta accesible desde MATLAB y abre esa carpeta como directorio de trabajo.
2. Para ejecutar `cd_ur5.m`, usa MATLAB con Symbolic Math Toolbox. El cálculo simbólico se ejecuta en MATLAB.
3. Para ejecutar `ci_ur5.m`, `cc_ur5.m` o `t_ur5.m`, abre `UR5.rdk` en RoboDK, selecciona el modo de simulación y agrega la carpeta de la API de RoboDK al path de MATLAB para que encuentre `Robolink`. La cinemática inversa utiliza también la función `rotm2axang`.
4. Ejecuta cada script por separado. Cada uno inicia limpiando el espacio de trabajo y define sus propias condiciones iniciales.

[Consultar las evidencias de ejecución](resultados.html)
