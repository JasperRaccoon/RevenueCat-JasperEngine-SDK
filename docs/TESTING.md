# Pruebas reproducibles

Los casos incluidos no necesitan claves, usuarios de tienda ni productos del juego. La primera compilación descarga dependencias de Maven y SwiftPM. El SDK oficial usa datos sintéticos, con respuestas interceptadas en memoria dentro de una aplicación aislada. La prueba principal ejecuta Test Store. Una suite adicional usa StoreKit 2 local con un catálogo de Xcode. Se usan exclusivamente un AVD y un simulador iOS dedicados. No reutilices el transporte de pruebas en una aplicación real.

Ejecuta los comandos de esta guía desde la raíz del SDK. Define `JASPER_ENGINE` con la ruta absoluta a `engine` de la distribución `nightly-20261213`. La guía de [instalación](../INTEGRATION.md) indica las versiones de compilador y plataforma.

## Contrato y ejemplos

```sh
python3 tools/check.py
python3 -m unittest discover -s tests -v
lua tests/lua/spec.lua
```

- `tools/check.py` contrasta las tablas Lua con los dispatch de Kotlin y Swift, los nombres de eventos, dependencias, versiones, tipos y documentación. Cada enlace de [COVERAGE.md](COVERAGE.md) apunta a una rama nativa o a una entrada de prueba. La presencia de una rama no demuestra que esa función se haya probado con una cuenta comercial.
- El instalador se prueba en directorios temporales con nombres de ruta personalizados, permisos de sustitución, enlaces externos, diferencias entre versiones, exclusión de datos de prueba y creación de proyectos aislados.
- `tests/lua/spec.lua` usa Lua 5.4 y dobles locales de `Native` y `SaveGame`. Cubre validación y normalización de parámetros, conservación del contexto, nulos, eventos, identidad, reentrada, control de compras y persistencia de los ejemplos. También se ejecuta la fachada Lua dentro de los dos juegos exportados.

Para repetir la comprobación de autoría con el editor y Lua Language Server, proporciona la ruta de cada ejecutable y los stubs completos de esta nightly. Si solo tienes el editor puedes omitir los argumentos `--server` y `--stubs`. La prueba instala el plugin en un proyecto temporal y analiza los cinco scripts con Lua 5.4.

```sh
python3 tools/check_lua.py --editor /ruta/jasperengine-editor \
  --server /ruta/lua-language-server --stubs /ruta/stubs
```

Los stubs deben incluir `Native.lua`. Con las fuentes de JasperEngine de la misma versión puedes generarlos sin cambiar tu proyecto.

```sh
scratch=$(mktemp -d)
python3 /ruta/al/repo/JasperEngine/generate_lua_stubs.py \
  "$JASPER_ENGINE/core/script/binding" "$JASPER_ENGINE/core" \
  "$scratch/LuaStubs.h" --out-dir "$scratch/stubs"
```

Para comprobar el inventario de Unity contra la fuente original, extrae [purchases-unity 11.4.0](https://github.com/RevenueCat/purchases-unity/tree/11.4.0/RevenueCat/Scripts) y apunta a la carpeta que contiene `Purchases.cs` y `PurchasesConfiguration.cs`.

```sh
python3 tools/check.py --unity-scripts /ruta/purchases-unity/RevenueCat/Scripts
```

El comprobador verifica los hashes SHA-256 de los ficheros normalizados a LF y las posiciones de los métodos. Usa `--write` solo para regenerar la matriz y las anotaciones después de revisar cambios del contrato. Revisa el diff y ejecuta el comprobador de nuevo sin esa opción.

El [inventario nativo y de UI de Unity](NATIVE.md) se puede reproducir con los árboles de fuentes de [Android 11.10.0](https://github.com/RevenueCat/purchases-android/tree/11.10.0), [iOS 5.110.0](https://github.com/RevenueCat/purchases-ios/tree/5.110.0) y [Unity 11.4.0](https://github.com/RevenueCat/purchases-unity/tree/11.4.0). Cada ruta apunta a la raíz de la versión correspondiente.

```sh
python3 tools/check.py --android-source /ruta/purchases-android \
  --ios-source /ruta/purchases-ios --unity-source /ruta/purchases-unity \
  --unity-scripts /ruta/purchases-unity/RevenueCat/Scripts
```

La herramienta coteja los archivos indicados en `tools/surface.py` con `docs/native-apis.json`. Extrae nombres y primeras líneas de declaración mediante patrones de texto. Agrupa las sobrecargas, incluye excepciones explícitas y comprueba que la entrada Lua exista en la plataforma. Una actualización de los SDK requiere también revisar a mano cambios de firmas, argumentos, tipos de respuesta y nuevos archivos del proveedor.

## Aplicaciones nativas aisladas

Los casos comunes de [cases.json](../tests/fixtures/cases.json) se completan con [android.json](../tests/fixtures/android.json) o [ios.json](../tests/fixtures/ios.json). Cada entrada indica método, argumentos, campos esperados, código de error opcional y botón que debe pulsar la prueba. `@` indica la raíz de la respuesta, `!string` una cadena no vacía y los índices de arrays de la prueba JSON empiezan en cero. Los índices Lua empiezan en uno.

El controlador pulsa las opciones del diálogo **Test Store Purchase** para simular compra de consumible, cancelación, error y compra de suscripción. Se ejecutan las rutas de producto y paquete. Se comprueba el identificador de deduplicación, el evento de compra y el contexto de la petición de recibo. Un paquete ausente y un cambio de SKU entre la selección y la compra se rechazan antes del diálogo. Otros casos comprueban caché, restauración, oferta oculta, monedas, login, logout, presentación y cierre de paywall, footer y Customer Center incrustado. El entorno de prueba no muestra anuncios ni almacena el contenido de recibos en los informes.

La oferta `approval` usa una plantilla configurada con un botón `Review purchase`. Los dos controladores de UI lo pulsan, rechazan la primera solicitud de inicio y aceptan la segunda. Solo entonces abren el diálogo de Test Store y lo cancelan. También inyectan una continuación del delegado oficial para comprobar el rechazo y la caducidad sin comprar. En iOS hay pruebas adicionales de oferta ausente y de vista sin plantilla. Consulta los [límites de la interceptación](LIMITS.md).

El sexto elemento opcional `cancelOwner` retira el receptor de una compra iniciada y exige el evento global al completarse. También se compra desde un paywall modal, se cierra otro y se abre y cierra Customer Center. En modo `MY_APP` se pulsan los botones de compra y restauración en la vista incrustada y se resuelven desde el puente con cancelación. Hay casos negativos para solicitudes caducadas, cambios de identidad mientras hay una vista abierta y modalidades de pago incompatibles.

El seguimiento publicitario está desactivado durante las pruebas de eventos. Se pasan valores de prueba a los métodos del SDK y se procesa una respuesta de verificación con una recompensa de moneda y otra de acceso. El canje web se ejecuta con un enlace sintético y una respuesta local. También se comprueba que las llamadas que requieren IAM rechazan la operación cuando está deshabilitado. En Android Test Store el rechazo de `purchaseSubscriptionOption` verifica la restricción a Google Play.

### Android

Necesitas JDK 21, Android SDK 36, NDK 28.2.13676358, CMake y `adb` en PATH. Usa un AVD dedicado con la interfaz en inglés, iniciado y desbloqueado. Ajusta el número de puerto a tu emulador. El script comprueba que es un emulador, instala su APK de pruebas y borra solo los datos de `dev.jasper.rcsmoke`.

```sh
export JASPER_ENGINE=/ruta/editor/engine
export ANDROID_SERIAL=emulator-5678
export JOBS=3
bash tests/android/run.sh
bash tests/android/run.sh --release
```

Como alternativa a `JASPER_ENGINE`, define `GRADLEW` con la ruta del wrapper de Android Studio y `JASPER_ANDROID_BRIDGE` con la de `platform/android/java-bridge`. Si has aislado el servidor ADB, conserva `ADB_SERVER_SOCKET` al ejecutar el script. Se ejercita el registro Java, la serialización JNI y el plugin Kotlin. La Activity se recrea en el mismo proceso y la prueba comprueba que Purchases sigue configurado.

La variante `--release` compila el host aislado sin `FLAG_DEBUGGABLE` y lo firma con la clave local de depuración para poder instalarlo en el emulador. Solo ejecuta [release.json](../tests/fixtures/release.json) y confirma que la clave de pruebas se rechaza sin inicializar Purchases.

### iOS

Necesitas Xcode, Ruby con la gema `xcodeproj` y un simulador en inglés ya iniciado. `SIMULATOR_ID` es el UDID del simulador dedicado de `xcrun simctl list devices booted`. El script comprueba el destino, genera `Smoke.xcodeproj` con el puente Objective-C del motor y desinstala `dev.jasper.rcsmoke` de ese simulador antes de cada prueba.

```sh
export JASPER_ENGINE=/ruta/editor/engine
export SIMULATOR_ID="<UDID-del-simulador>"
export JOBS=3
bash tests/ios/run.sh
bash tests/ios/run.sh --release
```

Puedes indicar `JASPER_APPLE_BRIDGE` con la ruta a `platform/apple`, `DERIVED_DATA` y `PACKAGE_CACHE` con rutas absolutas locales. El test de UI ejecuta los casos secuencialmente y valida el resultado final. En Release el script instala la app del simulador y espera `PASS release` en el archivo temporal de estado. La cabecera `JasperRCBuild.h` lee la macro de compilación de Clang. Es importante conservarla en el plugin porque esta nightly también puede optimizar Swift en Debug.

La aplicación nativa Debug también comprueba `checkSDKHealth` y `getSDKHealthReport` con un catálogo que produce un aviso y otro con un bundle ID distinto. La variante Release añade [tres verificaciones de iOS](../tests/fixtures/ios-release.json) que exigen el rechazo del diagnóstico sin iniciar Purchases. En la escena del juego se prueba el chequeo moderno tanto con el Debug normal de esta nightly como con el [flag de Swift](../INTEGRATION.md#diagnóstico-de-revenuecat-en-ios) para activar el informe completo.

### StoreKit local con XCTest

Usa un simulador dedicado iOS 26.2 iniciado y `JASPER_ENGINE` definido como en el apartado anterior. Esta variante solo se compila para simulador y Debug. El script vuelve a crear el proyecto temporal. Ejecuta las variantes iOS de una misma copia del repositorio de manera secuencial.

```sh
export SIMULATOR_ID="<UDID-del-simulador-iOS-26.2>"
bash tests/ios/run.sh --storekit
```

El [XCTest](../tests/ios/StoreKitTests.m) crea una [SKTestSession](https://developer.apple.com/documentation/storekittest/sktestsession) con [Offline.storekit](../tests/ios/Offline.storekit). Vacía las transacciones de esa sesión al empezar y terminar. Desactiva los diálogos de la sesión y exige esa condición antes de configurar el SDK. El plugin usa StoreKit 2 y un identificador de prueba sin valor comercial. [El host aislado](../tests/ios/StoreKitHost.m) mantiene la respuesta sintética de RevenueCat en memoria. No modifica la configuración de una tienda o proyecto reales.

1. Lee los productos y un placement, compra dos veces el mismo paquete consumible y compra dos unidades en una tercera operación. Exige tres identificadores de transacción distintos, iguales a los de StoreKit, cantidad correcta y la misma clave en evento y callback.
2. Activa `Ask to Buy` para la compra permanente, comprueba `payment_pending` sin evento de compra completada ni acceso, y rechaza la petición en la sesión local. Desactiva la opción antes de probar una compra independiente aprobada.
3. Compra la suscripción mensual y ejecuta la restauración. Exige en CustomerInfo los dos accesos devueltos por la respuesta sintética.

**Repetición de consumibles.** Para el endpoint local de recibos, `subscriber.non_subscriptions[sku]` debe incluir una entrada cuyo `store_transaction_id` coincida con el `transaction_id` del POST de la tienda. Si se omite, [TransactionPoster.shouldFinish](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/TransactionPoster.swift#L252) puede dejar la compra sin finalizar y el intento siguiente puede entregar el mismo ID. El host genera la respuesta por transacción. Nunca finalices manualmente una compra gestionada por RevenueCat para sortear el problema ni acredites otra vez una clave ya vista.

Con Xcode 26.6 la prueba pasó en iOS 26.2. En la imagen 26.5 observamos `SKInternalErrorDomain 3` al comprobar `disableDialogs` y el test se detuvo antes de la compra. Las pruebas ordinarias de Test Store y el juego exportado sí pasan en 26.5. Este resultado es local a los runtimes probados. La suite no acredita validación de recibos por los servicios de Apple o RevenueCat.

## Juego completo sin configuración

Crea una copia de [examples/smoke](../examples/smoke) fuera del SDK. Instala el plugin en la copia y vuelve a exportar desde fuentes.

```sh
scratch=$(mktemp -d)
cp -R examples/smoke "$scratch/game"
python3 tools/install.py "$scratch/game"
python3 tools/install.py "$scratch/game" --check
jasperengine-editor export --project "$scratch/game" --out "$scratch/android" --platform android
jasperengine-editor export --project "$scratch/game" --out "$scratch/ios" --platform ios
```

Compila con las órdenes de [INTEGRATION.md](../INTEGRATION.md) e inicia el juego. La escena imprime `[JasperRevenueCat] PASS` con la plataforma y la versión de Purchases tras probar el registro, la llamada síncrona, el callback asíncrono, el alta y baja del listener y los errores de configuración y parámetros. No llama a `configure`.

Para repetir la prueba automáticamente, define `ANDROID_SERIAL` o `SIMULATOR_ID` como antes. El ejecutor comprueba el paquete, la escena y el destino antes de instalar. Usa el proyecto de ejemplo recién exportado. Los comandos de Android siguientes son para un AVD x86_64.

```sh
studio="$scratch/android/workspaces/androidstudio"
init="$PWD/tests/android/local-signing.gradle"
export ANDROID_USER_HOME="$scratch/android-home"
mkdir -p "$ANDROID_USER_HOME"
export JASPERENGINE_ANDROID_ABIS=x86_64
(cd "$studio" && bash gradlew :app:assembleDebug)
python3 tests/game/run_smoke.py "$studio/app/build/outputs/apk/debug/app-debug.apk"
(cd "$studio" && bash gradlew -I "$init" :app:assembleRelease)
python3 tests/game/run_smoke.py "$studio/app/build/outputs/apk/release/app-release.apk"
```

La opción `-I` solo se utiliza en este proyecto aislado y mantiene la variante Release sin depuración. Firma el APK del emulador con la clave local de depuración de la carpeta de pruebas indicada mediante ruta absoluta. Omite esa opción para los paquetes de distribución. Para el simulador de iOS, ejecuta desde el Mac las dos configuraciones de la misma escena.

```sh
for config in Debug Release; do
  xcodebuild -project "$scratch/ios/workspaces/xcode/JasperEngine.xcodeproj" -scheme 'JasperEngine iOS' \
    -configuration "$config" -destination "platform=iOS Simulator,id=$SIMULATOR_ID" \
    -derivedDataPath "$scratch/derived" CODE_SIGNING_ALLOWED=NO ONLY_ACTIVE_ARCH=YES build
  python3 tests/game/run_smoke.py "$scratch/derived/Build/Products/$config-iphonesimulator/JasperEngine.app"
done
```

## Juego completo con compra simulada

Genera un proyecto nuevo y aislado para las pruebas de integración. El generador rechaza directorios existentes. Reserva `dev.jasper.rcgame` en el simulador y el emulador para estos juegos de pruebas.

```sh
scratch=$(mktemp -d)
python3 tests/game/create.py "$scratch/game"
jasperengine-editor export --project "$scratch/game" --out "$scratch/android" --platform android
jasperengine-editor export --project "$scratch/game" --out "$scratch/ios" --platform ios
```

La carpeta adicional `plugins/native/RevenueCatFixtures` instala en el proceso las respuestas sintéticas. La [escena de prueba](../tests/game/Smoke.lua) usa el plugin de producción, un placement con regla de segmentación, otro oculto y un producto de prueba. Reutiliza una instancia ya configurada con [Store](../examples/store.lua), rechaza una autorización y acepta otra. Compra con `purchasePackage` y verifica los campos del recibo, la igualdad de las claves del evento y el callback, el abono único de 99 monedas y el bono diario una vez por día UTC. Las dos notificaciones llegan al monedero en el mismo fotograma y se repite una tras guardar. También usa la UI sobre la superficie de JasperEngine, la restauración y el cambio de cuenta.

[remote_config.py](../tests/game/remote_config.py) genera en memoria una configuración binaria sintética para el SDK de estas versiones. Los SDK nativos procesan reglas, audiencias, flujos de checkpoint y recompensas. La escena valida una regla sin coincidencia, un presentador personalizado, la navegación atrás, la desvinculación con UI conservada, un error del flujo y el vencimiento por tiempo. También verifica el bloqueo del cambio de identidad durante la presentación y el rechazo de respuestas caducadas. La aplicación instalada de producción no usa este generador.

En Android, con el AVD dedicado y la ABI que corresponda, ejecuta las órdenes siguientes.

```sh
studio="$scratch/android/workspaces/androidstudio"
(cd "$studio" && JASPERENGINE_ANDROID_ABIS=x86_64 JASPERENGINE_ANDROID_JOBS=4 bash gradlew --max-workers=4 :app:assembleDebug)
python3 tests/game/run_android.py "$studio/app/build/outputs/apk/debug/app-debug.apk"
```

En el Mac, con `SIMULATOR_ID` y `JASPER_ENGINE` ya definidos, ejecuta lo siguiente.

```sh
xcodebuild -project "$scratch/ios/workspaces/xcode/JasperEngine.xcodeproj" -scheme 'JasperEngine iOS' \
  -configuration Debug -destination "platform=iOS Simulator,id=$SIMULATOR_ID" \
  -derivedDataPath "$scratch/derived" CODE_SIGNING_ALLOWED=NO ONLY_ACTIVE_ARCH=YES build
export JASPER_GAME_APP="$scratch/derived/Build/Products/Debug-iphonesimulator/JasperEngine.app"
bash tests/ios/run.sh --game
```

La prueba de Android espera `OFFLINE PASS android`. La de iOS comprueba con XCTest el marcador de fin de la escena. El juego completo es independiente del host nativo `dev.jasper.rcsmoke`. Si se reabre el juego con su almacenamiento intacto, el abono de la nueva transacción se suma exactamente una vez y el mismo día de prueba no vuelve a generar un bono.

## Comprobar el empaquetado del juego

En una exportación estándar con el código Lua sin transformar, compara los archivos compilados con la copia del SDK que has instalado.

```sh
python3 tools/check_build.py /ruta/app-debug.apk /ruta/app-release-unsigned.apk
python3 tools/check_build.py /ruta/app-release.aab
python3 tools/check_build.py /ruta/JasperEngine.app
```

El comando comprueba la presencia de la clase y el método del puente, el registro de Android y el SHA-256 de la única copia de `revenuecat.lua`. Busca marcas del transporte de prueba en los DEX o el ejecutable iOS, los scripts del juego y `game.json`. No imprime datos de esos archivos. En un AAB esta nightly usa `game_content/assets/` al ejecutar `:app:bundleRelease` por separado y admite `base/assets/` en una compilación conjunta con APK. El comando admite ambas distribuciones. Para iOS apunta a la carpeta `.app` antes de exportar un IPA.

Es una comprobación estática de las salidas locales estándar. Una versión que transforma, cifra o empaqueta los scripts de otra forma necesita una comprobación adaptada. El resultado no certifica la firma del binario ni que los pagos se procesen. Las pruebas de ejecutables y las de datos sintéticos tienen objetivos distintos.

## Resultados de la verificación

Revisión de 15 de diciembre de 2026 con JasperEngine `nightly-20261213` y las versiones de RevenueCat de [la guía de instalación](../INTEGRATION.md).

| Entorno | Resultado |
| --- | --- |
| Lua 5.4.8 y Python | 552 aserciones Lua y 21 pruebas de instalación, aislamiento, versiones y empaquetado correctas. Comprobadas las fuentes de Unity, Android e iOS con `tools/check.py`. |
| JasperEngine y LuaLS 3.19.4 | Los cinco scripts del SDK y ejemplos pasan `tools/check_lua.py` sin avisos ni errores con los stubs de la nightly. |
| AVD Android 14 API 34 x86_64 | 157 casos comunes y 15 específicos de Android correctos, incluida la recreación de la Activity. Dos casos Release correctos. |
| Simulador iOS 26.5 en Xcode 26.6 | 157 casos comunes y 29 específicos de iOS correctos mediante XCTest. Cinco casos Release correctos. |
| StoreKit 2 local en iOS 26.2 con Xcode 26.6 | Tres transacciones de consumibles, una de ellas de dos unidades, Ask to Buy pendiente y rechazado, compra permanente, suscripción y restauración en la sesión de XCTest. Fallo de inicialización de SKTestSession en 26.5 antes del pago. |
| Android con `--galaxy` | Gradle resolvió `purchases-store-galaxy:11.10.0`, comprobó metadatos de AAR y manifiesto de la app y compiló `:np-RevenueCat:assembleRelease`. Sin ejercicio de la tienda de Samsung. |
| Juego de integración con datos sintéticos | 54 operaciones en Android y 58 en iOS desde Lua. Compra Test Store, atribución, eventos, UI, checkpoints, guardado y diagnóstico de iOS. Se repitió la escena con los datos anteriores. |
| Juego de ejemplo sin configuración | Arrancó en Debug y Release en los dos simuladores con `PASS android 11.10.0` y `PASS ios 5.110.0`. Se generaron APK Debug y Release x86_64, APK y AAB Release arm64-v8a con R8, apps iOS Debug y Release de simulador y app Release arm64 para iOS sin firma de distribución. |
| Inspección de paquetes | `tools/check_build.py` aceptó esas siete salidas. En todas coincidió el módulo Lua y no se detectó el transporte de pruebas. Los [informes de Gradle y SwiftPM](../INTEGRATION.md#verificar-las-versiones-instaladas) coinciden con las versiones declaradas. |

El número de casos cuenta entradas de los JSON, incluidas las que verifican errores. Hay operaciones con más de un caso y otras sin caso directo. [COVERAGE.md](COVERAGE.md) lo detalla. Las pruebas usan el diálogo de Test Store o una sesión StoreKit local, con catálogo, usuario y respuestas de RevenueCat sintéticos. No se han utilizado dispositivos físicos, cuentas de pago, recibos de producción, anuncios ni cargos reales. No se ha certificado la entrega de compras fuera de la aplicación, una renovación real, las tiendas alternativas ni los servicios de backend que requieren cuentas o habilitación.

Durante la minimización Android R8 avisa de tablas de pila ausentes en `amazon-appstore-sdk:3.0.5`. La [instalación](../INTEGRATION.md#android) explica por qué se mantiene Amazon en las builds de Play que usan esta versión de Hybrid Common. Conviene volver a probar esa dependencia al cambiar de R8 o antes de distribuir en Amazon. Al generar símbolos de iOS Release, Xcode informa de símbolos de Jolt en `libjasperengine-ios.a(Memory.o)`. Ambas compilaciones finalizaron correctamente. El emulador AOSP carece de Play Services y usa la configuración binaria de pruebas. Los resultados no comprueban la integración con los servicios de Google o la descarga de la configuración de producción.
