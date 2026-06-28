# Calculadora CE (Lua) — Gen Z 2026 UI

Este repositorio contiene una calculadora diseñada para Cheat Engine 7.4+ escrita en Lua con una interfaz moderna (degradados, animaciones ligeras) y un evaluador en sandbox para mayor seguridad.

Archivos incluidos:

- calculadora_ce_modern.lua — Script principal listo para ejecutarse en "Lua Engine" de Cheat Engine.
- assets/icon.svg — Icono SVG simple de la app.

Cómo usar

1. Abrir Cheat Engine 7.4+.
2. Table -> Show Lua Engine.
3. Pegar el contenido de `calculadora_ce_modern.lua` y pulsar Execute (o guardar el `.lua` y File -> Execute script).

Características

- Interfaz con degradado dinámico y animaciones de hover.
- Soporte para funciones matemáticas: sin, cos, tan, sqrt, log, exp, abs, floor, ceil, rad/deg, pi.
- Memoria (MS, MR, MC, M+, M-) y historial con recuperación por doble clic.
- Evaluador sandbox para evitar la ejecución arbitraria de código.

Licencia

Incluye una licencia por defecto: puedes añadir un archivo LICENSE si quieres aplicar una licencia específica.

Contribuciones

Si deseas mejoras (más funciones, modo científico, guardado de historial en disco, o empaquetado como ejecutable), abre un issue o envía un pull request.
