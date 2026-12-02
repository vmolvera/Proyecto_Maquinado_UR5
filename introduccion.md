---
layout: default
title: 1. Introducción
nav_order: 2
---

# Introducción

El maquinado con un robot serial exige orientar la fresa y controlar su punto de herramienta (TCP) con respecto a la pieza. En este proyecto, los objetivos del grabado se programan en el marco **Superficie**, fijado sobre la placa. La fase de corte se modela a 1 mm por debajo de su cara superior.

## Del objetivo al movimiento

La estación distingue los movimientos de aproximación, descenso, corte y retirada. Entre letras, la punta sale del material antes de desplazarse al inicio del siguiente trazo. El marco de trabajo permite definir esos puntos sobre la placa, mientras que la cinemática del UR5 relaciona las poses objetivo con sus seis articulaciones.

## Entorno de trabajo

| Componente | Función |
| --- | --- |
| MATLAB | Cinemática directa e inversa, Jacobianos, control cinemático y planificación |
| RoboDK | Estación virtual, poses objetivo y reproducción del programa |
| Python | Actualización de la malla de la placa durante la simulación |
