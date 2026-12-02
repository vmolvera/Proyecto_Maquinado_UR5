---
layout: default
title: 7. Código fuente
nav_order: 8
---

# Código fuente

| Archivo | Función |
| --- | --- |
| [cd2_ur5.m](cd2_ur5.m) | Cinemática directa y Jacobiano geométrico de la brida |
| [cinematica_inversa_IBERO.m](cinematica_inversa_IBERO.m) | Solución geométrica, verificación y planificación |
| [objetivos_IBERO.csv](objetivos_IBERO.csv) | Objetivos y ángulos articulares exportados de RoboDK |
| [control_cinematico_UR5.m](control_cinematico_UR5.m) | Control cinemático de posición de la brida |
| [control_cinematico_UR5_TCP.m](control_cinematico_UR5_TCP.m) | Control cinemático de posición de la fresa |
| [Ejecutar_grabado_IBERO.py](Ejecutar_grabado_IBERO.py) | Reproducción del programa y actualización visual del surco |
| [UR5_Grabado_IBERO.rdk](UR5_Grabado_IBERO.rdk) | Estación de RoboDK del proyecto |

## Cálculo en MATLAB

Coloca el archivo de cinemática inversa y el CSV en la misma carpeta de MATLAB. Ejecuta:

```matlab
resultados = cinematica_inversa_IBERO();
```

La ejecución genera una tabla para las dos orientaciones y compara gráficamente los recorridos y velocidades. Para `cd2_ur5.m` se requiere Symbolic Math Toolbox.

## Animación en RoboDK

Abre la estación y agrega la API de RoboDK al Path de MATLAB para usar los modos `orientaciones`, `quintico` o `parametricas`. La macro Python utiliza la API `robodk` y el modo de simulación para representar el surco sobre el bloque.

[Consultar la guía de ejecución en GitHub](https://github.com/vmolvera/Proyecto_Maquinado_UR5/blob/main/Guia_Cinematica_Inversa_IBERO.md)
