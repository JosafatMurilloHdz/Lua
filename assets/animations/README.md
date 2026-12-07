# Animaciones Vectoriales (Rive / Flutter Impeller)

De acuerdo con `PLAN_MAESTRO_LUA.md` (§2, §9 y §10), Lúa utiliza un único enfoque de animación ligera a 60/120 fps:
- Trazados vectoriales nativos en Flutter (`CustomPainter` y animaciones implícitas) para el anillo interactivo del ciclo, la onda coral de confirmación, las curvas hormonales de referencia, la respiración diafragmática `4-7-8` y las transiciones anatómicas de las fases del ciclo.
- Carpeta reservada para archivos vectoriales compilados de **Rive** (`.riv`) cuando se incorporen piezas ilustradas personalizadas exportadas desde Rive Editor (sin duplicar librerías con Lottie).
