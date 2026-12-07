<div align="center">

<img src="./assets/banner_lua.png" alt="Banner oficial de Lúa" width="100%" />

<br />
<br />

# Lúa (`JosafatMurilloHdz/Lua`)

**Seguimiento inteligente del ciclo menstrual, fertilidad, embarazo y bienestar femenino para Android con privacidad total en tu celular.**

[![Plataforma](https://img.shields.io/badge/Plataforma-Android%20(Flutter)-FF6B81?style=flat-square)](#arquitectura-y-tecnologias)
[![Almacenamiento](https://img.shields.io/badge/Datos-SQLCipher%20%2B%20Argon2id-845EC2?style=flat-square)](#privacidad-en-el-celular-y-nube-personal)
[![Nube Personal](https://img.shields.io/badge/Respaldo-Google%20Drive%20%7C%20Local%20SAF-2EC4B6?style=flat-square)](#privacidad-en-el-celular-y-nube-personal)
[![Actualizaciones](https://img.shields.io/badge/Actualizaciones-In--App%20v%C3%ADa%20GitHub%20Releases-FF9E7D?style=flat-square)](#actualizaciones-directas-desde-github-releases)

</div>

---

## Presentación del Proyecto

<img src="./assets/logo_lua.png" alt="Logotipo de Lúa" width="130" align="right" />

**Lúa** (paquete `lua_ciclo`, repositorio **`JosafatMurilloHdz/Lua`**) es una aplicación móvil nativa para **Android** diseñada para acompañar a la mujer en el cuidado diario de su ciclo menstrual, su salud reproductiva y cada etapa del embarazo. Su diseño parte de una premisa muy concreta. Toma como referencia la calidez visual, el colorido dinámico y la sencillez que han vuelto tan familiar a la aplicación *Flo*, para que cualquier usuaria habituada a ese entorno la maneje sin esfuerzo desde el primer minuto.

A diferencia de las plataformas comerciales tradicionales, **Lúa** funciona sin publicidad ni ventanas emergentes de suscripción. Tampoco envía información íntima a empresas externas. Todo el historial médico, emocional y reproductivo se guarda cifrado dentro del propio teléfono, opera al cien por ciento sin conexión a internet y se respalda únicamente en **Google Drive** personal o en un archivo cifrado local mediante el selector nativo de Android (SAF).

> **Aviso médico:** **Lúa** es una herramienta de seguimiento personal y autoconocimiento. No constituye un método anticonceptivo certificado ni sustituye diagnósticos o consultas ginecológicas presenciales.

Para conocer a fondo cada pantalla, las reglas clínicas del algoritmo de predicción, el modelo de base de datos y la guía de desarrollo por etapas, consulta el documento completo de arquitectura en [**PLAN_MAESTRO_LUA.md**](./PLAN_MAESTRO_LUA.md).

---

## Qué Ofrece Lúa en el Día a Día

La experiencia principal gira alrededor de un **anillo visual animado** en la pantalla de inicio que cambia suavemente de color según el estado hormonal del momento: coral cálido durante la menstruación, turquesa fresco en la ventana fértil, lavanda luminoso en el día estimado de ovulación, durazno sereno en los días tranquilos sin pendientes por verificar y ámbar dorado durante el seguimiento del embarazo (con giro táctil háptico incorporado en `v1.x`).

El **motor adaptativo de predicción** aprende de la duración real de los ciclos mediante una media móvil ponderada que da prioridad a los meses más recientes y filtra variaciones aisladas. Si los ciclos varían más de siete días, la app ensancha la ventana fértil proyectada, limita las predicciones a tres meses con trazo tenue y muestra un aviso de confianza. También contempla casos especiales como ciclos anovulatorios, transición tras dejar anticonceptivos hormonales y un modo para ciclos muy irregulares o SOP. Si la usuaria emplea un método anticonceptivo, la interfaz distingue entre hormonales con pausa (pastilla combinada, parche, anillo), hormonales continuos o periódicos (minipíldora, inyectables), dispositivos hormonales de larga duración (implante, DIU hormonal) y DIU de cobre no hormonal. Además, al registrar actividad sexual muestra cinco etiquetas cualitativas claras (*Muy baja*, *Baja*, *Moderada*, *Alta* o *Máxima*), contempla la protección limitada del coito interrumpido y ofrece orientación discreta sobre anticoncepción de emergencia cuando corresponde.

Dentro del apartado educativo **Mi Cuerpo**, la aplicación integra contenidos ilustrados disponibles sin conexión a internet. Destaca el módulo interactivo **“¿Qué pasa dentro de tu cuerpo antes, durante y después del embarazo?”**, que explica de forma visual la preparación hormonal previa a la concepción, el desarrollo materno y del bebé semana a semana durante las cuarenta semanas de gestación, la recuperación física y emocional durante el posparto y una salida discreta y respetuosa en caso de pérdida gestacional. Este espacio se complementa con recomendaciones prácticas para mejorar la fertilidad, una guía de **alimentación basada en evidencia** (hierro con vitamina C, magnesio, omega-3 e hidratación) y un **catálogo visual de fluidos cervicales y tipos de sangrado** que orienta sobre qué cambios son normales y cuáles sugieren acudir a revisión ginecológica.

Por último, el panel de salud permite llevar un registro claro de cólicos, estados de ánimo y anomalías físicas. Un detector preventivo local identifica patrones irregulares como ciclos muy cortos o largos recurrentes, sangrados prolongados o dolor incapacitante. En caso de consulta médica, un solo toque genera un **informe ginecológico en PDF** completamente sin conexión (con borrado temporal automático tras compartirlo). La experiencia cierra con diseño accesible (contraste WCAG AA, patrones e iconos que complementan el color y soporte para texto grande), un **widget nativo para la pantalla de inicio de Android**, recordatorios discretos en pantalla bloqueada, una guía rápida para aliviar cólicos y avisos opcionales para el conocimiento habitual de las mamas.

| Módulo Principal | Alcance Funcional en la Aplicación |
| :--- | :--- |
| **Anillo Hoy, Calendario y Widget** | Vista diaria interactiva, calendario accesible mensual y anual, días de calma, edición rápida de adelantos o atrasos, modo anticonceptivo hormonal y widget de inicio en Android. |
| **Fertilidad e Intimidad** | Ventana fértil completa (5 días previos, ovulación y 24 h posteriores), registro de relaciones sexuales, etiquetas cualitativas de probabilidad y consejos preconcepcionales. |
| **Antes, Durante y Después del Embarazo** | Línea de tiempo interactiva del ciclo fértil, evolución materna y fetal de la semana 1 a la 40, signos de alerta, posparto y salida sensible ante pérdida gestacional. |
| **Alimentación y Catálogo de Fluidos** | Nutrición con sustento clínico para aliviar síntomas, guía ilustrada de moco cervical y colores del sangrado, e identificación temprana de posibles infecciones. |
| **Anomalías y Bienestar** | Escalas de dolor, detección local de irregularidades (SOP, endometriosis, anemia), reporte médico en PDF, modo pareja opcional y notificaciones privadas. |

---

## Privacidad en el Celular y Nube Personal

Toda la información registrada en **Lúa** pertenece de manera exclusiva a la usuaria. En el teléfono, los registros se guardan dentro de una base de datos relacional **SQLite cifrada con SQLCipher (AES-256 en modo WAL)**, con verificación activa de cifrado al inicio y llave resguardada en **Android Keystore**, protegida con desbloqueo biométrico o PIN, `FLAG_SECURE`, teclado incógnito y `android:allowBackup="false"`. En cualquier momento puede exportar o importar un respaldo local manual vía Android SAF o utilizar el botón protegido de **“Borrar todos mis datos”**.

Para evitar cualquier pérdida de datos ante un cambio o extravío del celular, cada respaldo completo `.luabackup` (JSON versionado y comprimido de `50 KB` a `300 KB`) utiliza **cifrado de sobre con AES-256-GCM y AAD**: una llave aleatoria `DEK` cifra el contenido para permitir respaldos nocturnos silenciosos con `WorkManager` y se envuelve por duplicado en el encabezado mediante una **contraseña de respaldo derivada con Argon2id** y un **código de recuperación imprimible**. Las copias se guardan de forma automática en **Google Drive** (contenedor oculto `appDataFolder`, con historial rotativo de las últimas cinco copias) o en almacenamiento local vía SAF.

---

## Actualizaciones Directas desde GitHub Releases

**Lúa** cuenta con un sistema de distribución continua conectado directamente con la sección **Releases** de este repositorio público (`JosafatMurilloHdz/Lua`) en GitHub, pensado para que la aplicación instalada en Android se mantenga al día sin abrir navegadores ni descargar archivos `.apk` de forma manual:

1. Al publicar una nueva etiqueta de versión en el repositorio (por ejemplo `v1.0.0`), un flujo automatizado en **GitHub Actions** ejecuta las pruebas del motor menstrual, valida que la etiqueta coincida con `pubspec.yaml`, compila el binario optimizado `arm64-v8a`, lo firma con el mismo certificado privado de producción (respaldado también en un gestor de contraseñas fuera de GitHub) y publica el paquete junto con su huella `SHA-256` y las notas de versión en **GitHub Releases**.
2. En la primera instalación fuera de Google Play Store, Android mostrará un aviso estándar de **Google Play Protect** y solicitará una única vez el permiso para instalar actualizaciones desde **Lúa**.
3. En adelante, la aplicación instalada consulta periódicamente la última versión publicada en `JosafatMurilloHdz/Lua`. Al pulsar **“Actualizar ahora”**, descarga la actualización en segundo plano, comprueba de forma obligatoria la integridad de la descarga con `SHA-256` e invoca al instalador nativo de Android (`PackageInstaller`), con lo cual actualiza el programa sobre sí mismo, conserva intactos los ciclos, reprograma las alarmas y limpia el APK temporal al volver a abrir la app.

---

## Alcance de la Liberación `1.0.0` y Hoja de Ruta

La liberación inicial **`v1.0.0`** ya integra todas las capacidades implementadas en el repositorio a lo largo de sus hitos de desarrollo:

* **Núcleo diario y seguridad:** base local cifrada SQLCipher + Drift, desbloqueo biométrico o PIN, `FLAG_SECURE`, teclado incógnito, onboarding rápido, motor clínico adaptativo completo (modos anticonceptivos, SOP y calibración post-hormonal), pantalla “Hoy” con anillo interactivo háptico, registro diario (`+`), alarmas exactas persistentes, respaldo cifrado de sobre (`.luabackup`) en **Google Drive** y **Android SAF**, y actualizador OTA desde GitHub Releases.
* **Salud, widgets y guía offline:** widgets nativos de Android (`2x2` y `4x1`), vista anual, catálogo ilustrado de 12 fluidos cervicales y sangrados, detector preventivo de anomalías, exportador de informe ginecológico en PDF 100 % offline, guía de alivio para cólicos, historias diarias, curvas hormonales de referencia, nutrición basada en evidencia y el módulo interactivo *“Antes, Durante (semanas 1–40) y Después del embarazo”* con salida sensible ante pérdida gestacional.
* **Próximas versiones (`v1.x` / `v2.0`):** incorporación de animaciones vectoriales interactivas en **Rive** (actualmente renderizadas con `CustomPainter` y SVG locales) y optimizaciones adicionales de tamaño con R8 tras pruebas en dispositivos físicos.

---

## Arquitectura y Tecnologías

| Capa del Sistema | Tecnología Seleccionada | Propósito Técnico |
| :--- | :--- | :--- |
| **Interfaz y Lógica Móvil** | Flutter (Dart) + Riverpod + `go_router` (`minSdk = 26`) | Renderizado fluido a 60/120 fps, temas accesibles WCAG AA y compilación nativa ARM64. |
| **Animaciones Interactivas** | `CustomPainter` en `v1.0` y **Rive** en `v2.0` | Anillo del ciclo, gráficas de referencia e ilustraciones anatómicas con un solo motor vectorial. |
| **Base de Datos y Seguridad** | Drift + SQLCipher (`WAL`) + Keystore + Argon2id + AES-GCM | Almacenamiento local cifrado AES-256, cifrado de sobre para respaldos y desbloqueo biométrico. |
| **Respaldo Personal** | Google Drive (`appDataFolder`) + Android SAF | Respaldo automático cifrado en Google Drive y exportación portable en archivo local. |
| **Despliegue y Auto-Actualización** | GitHub Actions + Releases OTA (`PackageInstaller`) | Compilación firmada continua e instalación directa desde dentro de la app instalada. |

---

## Documentación y Recursos del Repositorio

* [**PLAN_MAESTRO_LUA.md**](./PLAN_MAESTRO_LUA.md): Plan detallado de experiencia de usuario, fórmulas de estimación del ciclo, módulos educativos, esquema de tablas, respaldo en la nube y flujo de actualización vía GitHub.
* [**assets/logo_lua.png**](./assets/logo_lua.png) y [**assets/logo_lua.svg**](./assets/logo_lua.svg): Logotipo oficial en alta resolución y versión vectorial escalable.
* [**assets/banner_lua.png**](./assets/banner_lua.png): Imagen oficial de cabecera y presentación visual de la marca **Lúa**.
