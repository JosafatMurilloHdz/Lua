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

## 2. Configuración de GitHub Actions Secrets (en `JosafatMurilloHdz/Lua`)

En el repositorio privado de desarrollo `JosafatMurilloHdz/Lua`, entra a **Settings > Secrets and variables > Actions** y registra los siguientes secretos:

1. `LUA_KEYSTORE_BASE64`: contenido del archivo `lua-release-key.jks` codificado en Base64 en una sola línea.
2. `LUA_KEYSTORE_PASSWORD`: contraseña del almacén de llaves.
3. `LUA_KEY_ALIAS`: alias de la llave (por ejemplo `lua-release`).
4. `LUA_KEY_PASSWORD`: contraseña de la llave privada.
5. `LUA_RELEASES_TOKEN`: **Fine-grained Personal Access Token** de GitHub con permiso **Contents: Read and write** limitado únicamente al repositorio público `JosafatMurilloHdz/Lua-releases` (para publicar los releases y `version.json` desde el repo privado).
6. `GOOGLE_OAUTH_CLIENT_ID` (opcional): identificador OAuth 2.0 (`serverClientId`) si se requiere intercambio con backend; en Android basta con registrar las credenciales OAuth por paquete `app.luaciclo.android` + `SHA-1`.

## 3. Publicación automática de una nueva versión (OTA)

El código fuente, las pruebas y el CI residen en `JosafatMurilloHdz/Lua` (privado), mientras que los binarios públicos (`app-arm64-v8a-release.apk` y `version.json`) se publican exclusivamente en `JosafatMurilloHdz/Lua-releases` (público, sin código fuente).

Para publicar una nueva versión, actualiza `version:` en `pubspec.yaml` (subiendo el número tras el `+`) y sube una etiqueta semántica que coincida:

```bash
git tag v1.0.1
git push origin v1.0.1
```

El flujo `.github/workflows/release_apk.yml` ejecutará las pruebas automáticas, compilará y firmará el APK y publicará el Release en `JosafatMurilloHdz/Lua-releases`.

## 4. Configuración de Google Cloud para Google Drive (`appDataFolder`)

Si deseas habilitar el respaldo nocturno hacia Google Drive en dispositivos reales:

1. Crea un proyecto en Google Cloud Console y habilita la **Google Drive API**.
2. Configura la pantalla de consentimiento OAuth en modo **Production** (en modo prueba los permisos caducan cada 7 días) con el alcance mínimo `https://www.googleapis.com/auth/drive.appdata`.
3. Crea credenciales OAuth para Android con el identificador de paquete `app.luaciclo.android` y la huella `SHA-1` del archivo `lua-release-key.jks`.
