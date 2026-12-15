# Instalación en JasperEngine

## Requisitos verificados

- JasperEngine `nightly-20261213` con el puente `Native` y plugins con nombre. Se usó la exportación desde fuentes.
- Android con SDK 36, mínimo 24, JDK 21, NDK 28.2.13676358 y el Gradle Wrapper del motor. El exportado usa AGP 9.4.1 con Kotlin integrado. El host real es `MainActivity → GameActivity → AppCompatActivity → FragmentActivity`. Las vistas nativas necesitan una actividad `FragmentActivity` reanudada.
- iOS con destino mínimo 15.0. Verificado en Xcode 26.6 con Swift Package Manager. El código Swift usa las cabeceras del puente que genera el motor. La compilación de simulador no necesita firma de distribución.
- Un proyecto de RevenueCat con una aplicación por tienda y sus claves públicas. Consulta la [instalación de Android](https://www.revenuecat.com/docs/getting-started/installation/android), [iOS](https://www.revenuecat.com/docs/getting-started/installation/ios) y [Unity](https://www.revenuecat.com/docs/getting-started/installation/unity). El código Unity no forma parte del juego.

## Copiar el plugin

Ejecuta desde la raíz de este repositorio.

```sh
python3 tools/install.py /ruta/al/juego
python3 tools/install.py /ruta/al/juego --check
```

El proyecto debe contener `project.yaml`. Si `luaDir` se hereda de otra configuración, pasa `--lua-dir scripts` o la carpeta Lua relativa que corresponda. Para actualizar, revisa los cambios locales, usa `--update` y vuelve a exportar. Los archivos extra de una versión anterior no se borran automáticamente.

La copia manual equivalente es la siguiente.

```text
proyecto/
  project.yaml
  <luaDir>/revenuecat.lua
  plugins/native/RevenueCat/
    plugin.yaml
    android/
      AndroidManifest.xml
      JasperRevenueCat.kt
      RCStore.kt
      RCEmbedded.kt
      RCViews.kt
    ios/
      JasperRevenueCat.swift
      JasperRCBuild.h
      JasperRCStore.swift
      JasperRCViews.swift
      JasperRCEmbedded.swift
```

Copia la carpeta completa. Jasper detecta `JasperRevenueCat` y registra el plugin. El fichero `settings.json` en la raíz de este repositorio alimenta los proyectos de prueba aislados. **No lo mezcles con la configuración del juego.** Los ejemplos, las pruebas y los datos sintéticos quedan fuera de producción.

## Android

En `project.yaml` conserva los ajustes del juego y comprueba estos campos.

```yaml
android:
  packageName: dev.example.game
  minSdk: 24
  targetSdk: 36
```

El manifiesto de biblioteca declara `android.permission.INTERNET`. Billing llega mediante las dependencias de RevenueCat. El motor añade las reglas de conservación para el registro por reflexión. Mantén el modo de inicio predeterminado de la actividad de compra o `singleTop` si personalizas el proyecto. [Guía de configuración](https://www.revenuecat.com/docs/getting-started/configuring-sdk).

El descriptor aporta `purchases-hybrid-common` y `purchases-hybrid-common-ui` 21.9.1 y `androidx.fragment:fragment-ktx:1.8.9`. Los dos primeros resuelven Purchases y RevenueCatUI 11.10.0. Usa las dependencias del descriptor una sola vez. No añadas un segundo cliente de Google Billing para la misma compra. El soporte de Amazon llega a través de Hybrid Common. Galaxy necesita su módulo opcional y configuración de tienda propia, según [los límites](docs/LIMITS.md).

**Dependencia de Amazon en Google Play.** El [cliente Android nativo](https://www.revenuecat.com/docs/getting-started/installation/android#other-stores) separa las tiendas. En este plugin, [Hybrid Common 21.9.1](https://github.com/RevenueCat/purchases-hybrid-common/blob/21.9.1/android/hybridcommon/build.gradle.kts#L53) declara `purchases-store-amazon` como dependencia de API y su [mapeador de producto](https://github.com/RevenueCat/purchases-hybrid-common/blob/21.9.1/android/hybridcommon/src/main/java/com/revenuecat/purchases/hybridcommon/mappers/StoreProductMapper.kt#L120) referencia `AmazonStoreProduct` al obtener los precios. Esta versión de la capa híbrida [no publica una variante exclusiva de Play](https://github.com/RevenueCat/purchases-hybrid-common/blob/21.9.1/android/settings.gradle.kts#L17). La instalación predeterminada conserva la dependencia también en Play. No excluyas el AAR ni el JAR para eliminar los avisos de R8. Consulta los [avisos de compilación](docs/TESTING.md#resultados-de-la-verificación).

Para una variante de Samsung con Galaxy Store instala el módulo opcional con las siguientes órdenes.

```sh
python3 tools/install.py /ruta/al/juego --galaxy
python3 tools/install.py /ruta/al/juego --galaxy --check
```

Usa también `--galaxy` al actualizar esa variante. Si partes de la instalación predeterminada añade `--update` para cambiar el descriptor. Para quitar la dependencia actualiza sin `--galaxy`. Elige en ejecución `store = "GALAXY"` con la clave pública correspondiente. Las [pruebas de Galaxy Store](https://www.revenuecat.com/docs/getting-started/installation/android#other-stores) requieren un dispositivo Galaxy con cuenta de Samsung. Para Amazon selecciona `store = "AMAZON"` en la instalación predeterminada. Separa las variantes de distribución y sus claves.

Desde una exportación con el editor de JasperEngine puedes generar un APK así.

```sh
jasperengine-editor export --project /ruta/al/juego --out /ruta/salida/android --platform android
cd /ruta/salida/android/workspaces/androidstudio
bash gradlew :app:assembleDebug
```

Para una comprobación rápida de los bindings sirve `bash gradlew :np-RevenueCat:compileDebugKotlin`. Comprueba en la salida que `JasperNativeRegistry.java` registra `dev.jasper.revenuecat.JasperRevenueCat`. Para publicar, usa las ABI y la firma de tu juego.

## iOS

```yaml
ios:
  bundleIdentifier: dev.example.game
  deploymentTarget: "15.0"
```

El descriptor enlaza StoreKit e incorpora los productos `PurchasesHybridCommon` y `PurchasesHybridCommonUI` de [SwiftPM](https://github.com/RevenueCat/purchases-hybrid-common/tree/21.9.1). En esta nightly la versión declarada se exporta como mínimo compatible hasta el siguiente major. Los tests aislados fijan 21.9.1 exacta. Para builds reproducibles conserva el `Package.resolved` de tu proyecto, verifica la resolución de Purchases 5.110.0 y usa `-onlyUsePackageVersionsFromResolvedFile` tras resolver el proyecto. Revisa los cambios de versión antes de actualizar. No hace falta CocoaPods.

```sh
jasperengine-editor export --project /ruta/al/juego --out /ruta/salida/ios --platform ios
cd /ruta/salida/ios/workspaces/xcode
xcodebuild -project JasperEngine.xcodeproj -scheme 'JasperEngine iOS' \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

Para un dispositivo o distribución, configura el equipo y las capacidades de la app en Xcode y App Store Connect. Comprueba In-App Purchase, contratos de la tienda y coincidencia de bundle ID. Si habilitas grupos de Keychain o App Groups, decláralos y firma la aplicación con los permisos correspondientes.

## Verificar las versiones instaladas

Tras compilar, comprueba los resultados de la resolución de dependencias del juego. Estos comandos se ejecutan desde el SDK y leen los informes sin modificar el proyecto.

```sh
studio=/ruta/salida/android/workspaces/androidstudio
python3 tools/check.py --android-report "$studio/app/build/outputs/sdk-dependencies/release/sdkDependencies.txt"

project=/ruta/salida/ios/workspaces/xcode/JasperEngine.xcodeproj
python3 tools/check.py --ios-resolved "$project/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
```

El informe de Android corresponde a una compilación Release con los metadatos de dependencias de AGP activados. Añade `--galaxy` para exigir los dos módulos de Samsung. El fichero de SwiftPM corresponde al proyecto Xcode exportado. Ambos controles fallan si las versiones resueltas difieren del inventario probado. Comprueba los plugins que compartan dependencias y revisa los cambios de API antes de aceptar una versión diferente.

## Configuración en ejecución

Entrega la tabla de opciones a `rc.configure` desde el controlador persistente del juego tras conocer la plataforma y el jugador. La clave procede de `publicKeys[rc.platform()]`. Una clave `appl_` corresponde a Apple y una `goog_` a Google. Las claves `test_` se rechazan en builds de distribución. Nunca uses una clave secreta de servidor. Usa identificadores estables y opacos y sigue las [reglas de identidad](https://www.revenuecat.com/docs/customers/identifying-customers).

1. Configura los productos reales en la tienda y en RevenueCat. Enlaza las compras permanentes o suscripciones con sus entitlements y organiza paquetes en [offerings](https://www.revenuecat.com/docs/offerings/overview).
2. Inyecta los identificadores de acceso y de [placements](https://www.revenuecat.com/docs/tools/targeting/placements) desde el estado del juego, un fichero local o la configuración que ya utilices. También puedes pasar una lista de productos a `getProducts`. Los precios localizados proceden de la tienda.
3. Suscríbete a `customerInfoUpdated` antes de configurar y lee `getCustomerInfo` al iniciar y reanudar. Usa `logIn` o `logOut` para cambiar de jugador. Descarta los paquetes seleccionados con la cuenta anterior.
4. Abre una compra o restauración desde una acción explícita. Espera al callback y comprueba el entitlement activo o la transacción consumible. Los [ejemplos](examples/store.lua) muestran el flujo con controles de concurrencia.

No hay catálogo propio, servidor, panel remoto adicional ni proxy por defecto. El SDK de RevenueCat se comunica con sus servicios y con las tiendas. Una app cliente no puede crear un SKU de la tienda al vuelo, fijar un precio arbitrario ni emitir credenciales administrativas.

## Reentrada y cambio de escena

En Android una nueva Activity puede iniciar Lua mientras Purchases sigue configurado en el mismo proceso. El controlador de la [guía rápida](README.md) consulta `rc.isConfigured()`, lee `rc.getState` si la instancia existe y comprueba la identidad antes de mostrar acceso o saldo. Solo configura si no existe. Dos pantallas que se inicien a la vez pueden recibir `already_configured` en la segunda llamada. Recupera el estado y comprueba el usuario.

Vuelve a registrar las escuchas del nuevo controlador y retira las anteriores. Si el usuario de la sesión es distinto usa `logIn` para la cuenta elegida. No arrastres derechos de una sesión anterior a un invitado. El [controlador de ejemplo](examples/store.lua) bloquea la tienda hasta resolver la identidad. Una reconexión no requiere restaurar las compras del jugador.

## Diagnóstico de RevenueCat en iOS

Consulta `state.healthDiagnostics` en la respuesta de `getState` o `configure`.

- `DISABLED` corresponde a una app Release. `checkSDKHealth` y `getSDKHealthReport` rechazan la petición con `unsupported`.
- `CHECK_ONLY` indica una app Debug con `DEBUG` en Clang y sin esa condición de compilación en Swift. Es la salida predeterminada observada en esta nightly. `checkSDKHealth` usa el método moderno si está compilado en RevenueCat. El informe detallado requiere también `DEBUG` en Swift.
- `REPORT` permite ambos diagnósticos. Para usarlo en el destino de iOS, añade `DEBUG` a **Swift Active Compilation Conditions** únicamente en la configuración **Debug**. Con Xcode y SwiftPM puedes hacerlo para una compilación concreta desde la carpeta `workspaces/xcode`.

```sh
xcodebuild -project JasperEngine.xcodeproj -scheme 'JasperEngine iOS' \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  'SWIFT_ACTIVE_COMPILATION_CONDITIONS=$(inherited) DEBUG' \
  CODE_SIGNING_ALLOWED=NO build
```

Los [diagnósticos modernos](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Support/PurchasesDiagnostics.swift#L233) requieren que la dependencia también esté compilada en Debug. Pueden acceder a la red. Una vez configurado el SDK, usa `checkSDKHealth` para conocer el resultado básico y `getSDKHealthReport` si necesitas el detalle. El campo `status` del informe clasifica el estado de configuración. No lo uses para determinar si una compra o suscripción es válida. La [referencia](docs/API.md#inicio-y-configuración) detalla el resultado.

### Compatibilidad con API obsoletas

- `PurchasesDiagnostics.testSDKHealth()` está obsoleto. El puente mantiene una implementación de compatibilidad para una dependencia sin `checkSDKHealth`. Swift puede avisar al compilar esa implementación aunque el ejecutable Debug utilice el método moderno. En Release no se permite ejecutar ninguno de los dos.
- `setAllowSharingStoreAccount` se conserva para juegos que ya usan esa política anterior. En proyectos nuevos controla la [transferencia al restaurar](https://www.revenuecat.com/docs/projects/restore-behavior) en RevenueCat. Revisa la regla existente antes de migrar un juego publicado. El aviso procede de [Hybrid Common](https://github.com/RevenueCat/purchases-hybrid-common/blob/21.9.1/ios/PurchasesHybridCommon/PurchasesHybridCommon/CommonFunctionality.swift#L95). Los setters de atribución que menciona el mensaje no configuran las transferencias.

## Diagnóstico

- Si `rc.isAvailable()` es falso, comprueba los archivos con `--check`, el registro y la compilación nativa. El editor de escritorio, la web y los reproductores sin plugin no hacen compras.
- Si aparece `not_ready` al presentar una vista, espera a que la actividad o la ventana del juego esté visible y libre de otros diálogos.
- Ante `already_configured` reutiliza `getState`. Si otro SDK controla la misma instancia de Purchases hay que coordinar la configuración, el delegado y los listeners.
- Un placement puede devolver `nil` de forma intencional. Comprueba la respuesta de `getOfferings`, la segmentación y la disponibilidad en la tienda. Evita sustituir una oferta oculta por la oferta por defecto.
- Para reproducir errores sin datos de jugadores usa las [pruebas locales](docs/TESTING.md). Mantén desactivados los logs detallados, identificadores y eventos de diagnóstico que no necesites.
- Antes de distribuir, ejecuta `python3 tools/check_build.py /ruta/al/paquete` sobre el APK, AAB o directorio `.app`. [Qué comprueba y qué formatos admite](docs/TESTING.md#comprobar-el-empaquetado-del-juego).
