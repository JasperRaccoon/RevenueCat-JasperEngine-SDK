# Integración para agentes de desarrollo

Esta guía sirve para añadir RevenueCat a un juego JasperEngine. Los parámetros exactos y los resultados están en [API.md](API.md). Antes de elegir una operación comprueba su plataforma en [COVERAGE.md](COVERAGE.md).

## Datos que debes localizar en el juego

- La versión de JasperEngine, `project.yaml`, la ruta `luaDir` y los plugins instalados. Revisa si otra integración ya configura Purchases o gestiona cobros.
- El controlador que persiste entre escenas y el ciclo de identidad del jugador. Localiza el cierre de sesión y la reanudación tras salir a la tienda.
- Las claves públicas del SDK por plataforma, los identificadores de entitlements, los placements y la relación producto → unidades para los consumibles. Obtén estos datos de la configuración aprobada del juego. No inventes productos, precios, permisos, claves ni IDs de cuenta.
- La fuente de saldo y la estrategia de deduplicación del proyecto. Si ya hay monedas gestionadas por RevenueCat, actualiza el saldo del SDK.

## Cambios mínimos

1. Desde este SDK ejecuta `python3 tools/install.py /ruta/al/juego` y luego el mismo comando con `--check`. Consulta [INTEGRATION.md](../INTEGRATION.md). Conserva el descriptor `plugin.yaml` y la cabecera `JasperRCBuild.h`. No copies `settings.json` ni el transporte de pruebas al juego.
2. En Lua usa `local rc = require("revenuecat")`. Si `rc.isAvailable()` es falso, deshabilita la UI de pago. Usa `rc.isConfigured()` y `rc.getState` para la reentrada. Si ya hay una instancia, valida la identidad antes de dar acceso.
3. Registra `rc.on("customerInfoUpdated", handler)` y pide CustomerInfo. El handler recibe CustomerInfo directamente. `rc.hasEntitlement(info, id)` lee el acceso activo. Retira cada escucha con `rc.off(token)` y descarta resultados de una sesión anterior.
4. Usa `rc.getCurrentOfferingForPlacement({placementIdentifier = id}, callback)`. Un resultado `nil` sin error puede ocultar la tienda. Muestra `pkg.product.priceString` y conserva el paquete asociado a cada botón.
5. Tras una pulsación explícita llama a `rc.purchasePackage(rc.packageParams(pkg), callback)`. Conserva `expectedProductIdentifier` al añadir opciones. Si recibes `product_unavailable` actualiza las filas, los precios y la confirmación del jugador. Para un paywall de RevenueCat usa `rc.presentPaywall(rc.paywallParams(offer), callback)`. No pierdas `presentedOfferingContext` al reconstruir argumentos.
6. El callback recibe `(result, message, code)`. Con cualquier error no concedas saldo. Para consumibles acepta solo una transacción con producto esperado, jugador correcto y `rc.transactionKey(result)`. El evento `purchaseCompleted` y el callback pueden representar la misma compra. El evento de paywall es `paywallPurchaseCompleted`. Lee [LIMITS.md](LIMITS.md) antes de diseñar la persistencia.
7. Conecta `restorePurchases` al botón de restaurar, `logIn` y `logOut` al flujo de cuenta y `getCustomerInfo` a la reanudación. Tras un cambio de cuenta descarta ofertas, callbacks y filas de compra previas.

## Criterios de entrega

- Comprueba que la instalación no altera otros plugins ni contiene `JasperRCFixture`. Reexporta desde fuentes para Android e iOS con la versión del juego.
- Ensaya reentrada, placement vacío, compra válida, cancelación, error, restauración, cambio de cuenta y doble notificación. [TESTING.md](TESTING.md) describe cómo reproducir las pruebas sin credenciales ni cargos.
- Distingue en el informe la compilación, ejecución en simulador, respuestas sintéticas y validación de la tienda real. Evita volcar claves, perfiles, recibos, enlaces de canje o tokens en logs.
- Si falta un ID de producto, una cuenta, un permiso o una capacidad de tienda, deja la función inactiva hasta disponer del dato. No sustituyas un resultado de pago por un éxito simulado en el juego.

Para adaptar un controlador existente revisa [store.lua](../examples/store.lua), [wallet.lua](../examples/wallet.lua) y [flows.lua](../examples/flows.lua). Los tres reciben valores del juego en ejecución.
