---
layout: default
title: Inicio
nav_order: 1
---

# Maquinado con un robot UR5

## Proyecto final de Robótica

**Universidad Iberoamericana Ciudad de México · Otoño 2026**

El proyecto desarrolla el recorrido de una fresa montada en un UR5 para grabar las letras **IBERO** sobre una placa. MATLAB se utiliza para calcular la cinemática y planificar el movimiento. RoboDK permite reproducir el programa de maquinado y visualizar el surco en la simulación.

---

## Información del proyecto

| Elemento | Información |
| --- | --- |
| Robot | Universal Robots UR5 de seis ejes |
| Herramienta de la estación | `Est. herr: Fresa_IBERO` |
| Pieza | Placa de 200 × 100 × 20 mm en el modelo |
| Programa | `Maquinado IBERO` |
| Profundidad nominal | 1 mm |
| Plataformas | MATLAB, RoboDK y Python |
| Autor | Víctor Manuel Olvera de la Cruz |

---

## Simulación final del grabado

<video controls playsinline preload="metadata" width="100%" style="max-width:100%;height:auto;" aria-label="Simulación final del grabado con el UR5 en RoboDK">
  <source src="{{ '/evidencia-ejecucion-robodk.mp4' | relative_url }}" type="video/mp4">
  <a href="{{ '/evidencia-ejecucion-robodk.mp4' | relative_url }}">Ver el video final en RoboDK</a>
</video>

---

## Desarrollo

1. **Cinemática directa.** Calculamos la posición y la orientación de la fresa a partir de las articulaciones del UR5.
2. **Cinemática inversa.** Obtuvimos las configuraciones articulares para las poses de trabajo.
3. **Control cinemático.** Simulamos el seguimiento de una referencia de posición para la punta de la fresa.
4. **Trayectorias.** Planificamos el recorrido de las letras IBERO y lo reprodujimos en RoboDK.
