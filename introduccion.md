---
layout: default
title: 1. Introducción
nav_order: 2
---

# Introducción

Este proyecto de Robótica estudia cómo utilizar un robot **Universal Robots UR5** para grabar las letras **IBERO** sobre una placa. El grabado plantea un problema de movimiento preciso. La punta de la fresa debe seguir el contorno de cada letra, mantener una orientación adecuada respecto a la superficie y retirarse de la pieza antes de pasar al siguiente trazo. La combinación de rectas y curvas en las letras permite estudiar distintos tipos de recorrido en una misma tarea.

El UR5 es un robot de seis articulaciones. Para describir su movimiento durante el grabado se utiliza el **punto central de la herramienta (TCP)**, ubicado en la punta de la fresa. Expresar su posición respecto a la placa permite describir el dibujo sobre la superficie y distinguir cuándo la herramienta se aproxima, recorre un trazo o se retira. En el modelo, el corte se plantea a una profundidad nominal de 1 mm.

El proyecto reúne la cinemática directa e inversa, el control cinemático y la planificación de trayectorias. La cinemática relaciona las posiciones de las articulaciones con la pose de la herramienta. El control cinemático permite estudiar cómo mover las articulaciones para que la punta siga una referencia de posición. La planificación define el recorrido y su evolución en el tiempo para reproducir la secuencia de grabado.

Los cálculos se desarrollan en **MATLAB** y el recorrido se reproduce en una estación virtual de **RoboDK**. Las gráficas cartesianas muestran cómo cambia la posición, la velocidad y la aceleración de la herramienta a lo largo de la trayectoria planificada. La grabación de la simulación muestra el movimiento del robot y de la fresa sobre la placa.
