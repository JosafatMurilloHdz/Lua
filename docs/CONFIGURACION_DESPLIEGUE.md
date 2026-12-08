# Guía de Firma, Despliegue OTA y Google Drive (`JosafatMurilloHdz/Lua`)

Este documento explica los pasos necesarios para generar la llave de firma de Android, configurar los secretos en GitHub Actions y activar las actualizaciones automáticas desde la propia aplicación instalada.

## 1. Generación de la llave de firma (`.jks`)

Todas las versiones de Lúa publicadas en GitHub Releases deben firmarse con exactamente el mismo archivo Keystore (`.jks`) para que Android permita actualizar sobre la versión previa sin borrar la base de datos cifrada SQLCipher.

```bash
keytool -genkey -v \
  -keystore lua-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias lua-release
```

Guarda una copia de respaldo del archivo `.jks` y sus contraseñas en un gestor personal fuera de GitHub. Nunca agregues el archivo `.jks` ni `android/key.properties` al repositorio.

Para compilar una versión `--release` localmente, coloca `lua-release-key.jks` dentro de `android/app/` y crea `android/key.properties` con el siguiente formato (excluido de Git):

```properties
storePassword=TU_CONTRASEÑA_KEYSTORE
keyPassword=TU_CONTRASEÑA_LLAVE
keyAlias=lua-release
storeFile=lua-release-key.jks
```

## 2. Configuración de GitHub Actions Secrets

En el repositorio `JosafatMurilloHdz/Lua`, entra a **Settings > Secrets and variables > Actions** y registra los siguientes secretos:

1. `LUA_KEYSTORE_BASE64`: contenido del archivo `lua-release-key.jks` codificado en Base64 en una sola línea.
2. `LUA_KEYSTORE_PASSWORD`: contraseña del almacén de llaves.
3. `LUA_KEY_ALIAS`: alias de la llave (por ejemplo `lua-release`).
4. `LUA_KEY_PASSWORD`: contraseña de la llave privada.

> Lúa ya no usa `GOOGLE_OAUTH_CLIENT_ID`: en Android, Google identifica la app por el paquete `app.luaciclo.android` y la huella `SHA-1` de la firma (ver sección 4). Si aún tienes ese secreto en GitHub, puedes borrarlo.

## 3. Publicación automática de una nueva versión (OTA)

Para compilar el paquete `lua-ciclo-<version>.apk` (ARM64), calcular su huella `SHA-256`, generar `version.json` y publicar la entrega en GitHub Releases, actualiza `version:` en `pubspec.yaml` (subiendo el número tras el `+`) y sube una etiqueta semántica que coincida con la versión de `pubspec.yaml`:

```bash
git tag v1.0.0
git push origin v1.0.0
```

El flujo `.github/workflows/release_apk.yml` ejecutará primero las pruebas automáticas y publicará los archivos listos para ser detectados por las instalaciones existentes de Lúa.

## 4. Configuración de Google Cloud para Google Drive (`appDataFolder`)

Si deseas habilitar el respaldo hacia Google Drive en dispositivos reales:

1. Crea un proyecto en Google Cloud Console y habilita la **Google Drive API**.
2. Configura la pantalla de consentimiento OAuth en modo **Production** (en modo prueba solo pueden entrar las cuentas agregadas como *Test users* y los permisos caducan cada 7 días) con el alcance mínimo `https://www.googleapis.com/auth/drive.appdata`.
3. Crea credenciales OAuth de tipo **Android** con el identificador de paquete `app.luaciclo.android` y la huella `SHA-1` de la firma de los APK publicados en GitHub Releases:

   ```text
   24:63:1C:44:EC:78:A7:F2:01:17:2F:14:8D:8C:64:B3:15:BE:AC:DB
   ```

   Si cambias de keystore, vuelve a calcular la huella (`keytool -list -v -keystore lua-release-key.jks`) y regístrala también. Los cambios tardan unos minutos en aplicarse.

### Diagnóstico de errores de Drive

La app muestra un mensaje claro y, cuando el problema es de configuración, un código corto:

| Código en el mensaje | Causa habitual |
| --- | --- |
| `código 10` | El paquete + `SHA-1` no están registrados en Google Cloud (o el cliente OAuth es de otro proyecto). |
| `código 12500` | Pantalla de consentimiento incompleta o cuenta que no es *Test user* mientras la app está en modo prueba. |
| `código 403` (Drive no habilitado) | La **Google Drive API** no está habilitada en el proyecto. |
