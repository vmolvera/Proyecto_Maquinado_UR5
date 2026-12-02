---
layout: default
title: Inicio
nav_order: 1
---

# Maquinado IBERO con un robot UR5

## Proyecto final de Robótica

**Universidad Iberoamericana Ciudad de México · Otoño 2026**

El proyecto desarrolla el recorrido de una fresa montada en un UR5 para grabar las letras **IBERO** sobre una placa. MATLAB se utiliza para calcular la cinemática y planificar el movimiento. RoboDK permite reproducir el programa de maquinado y visualizar el surco en la simulación.

[Descargar la entrega final v1.0.0](https://github.com/vmolvera/Proyecto_Maquinado_UR5/releases/download/v1.0.0/Proyecto_Maquinado_UR5_Final.zip){: .btn .btn-primary }

---

## Información del proyecto

| Elemento | Información |
| --- | --- |
| Robot | Universal Robots UR5 de seis ejes |
| Herramienta de la estación | `Fresa_IBERO` |
| Pieza | Placa de 200 × 100 × 20 mm en el modelo |
| Programa | `Maquinado IBERO` |
| Profundidad nominal | 1 mm |
| Plataformas | MATLAB, RoboDK y Python |
| Autor | Víctor Manuel Olvera de la Cruz |

---

## Visualización del grabado

[![Visualización geométrica de la placa grabada](vista-grabado.jpg)](Video_Grabado_IBERO.mp4)

[Ver simulación en RoboDK](resultados.html#ejecución-en-robodk){: .btn .btn-primary }

---

## Desarrollo

1. Calcular la pose de la brida y de la punta de la fresa a partir de las articulaciones.
2. Resolver las poses de corte y aproximación con Levenberg–Marquardt y planificar el recorrido de las letras.
3. Simular el maquinado y documentar el resultado visual.

[Consultar resultados](resultados.html){: .btn } [Consultar código fuente](codigo-fuente.html){: .btn }
