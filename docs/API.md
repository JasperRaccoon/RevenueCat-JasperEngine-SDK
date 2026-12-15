# Referencia de Lua

```lua
local rc = require("revenuecat")
local call = rc.getCustomerInfo({fetchPolicy = "FETCH_CURRENT"}, function(result, message, code)
    if code then return end
    -- Actualizar el acceso con result.entitlements.active
end, {owner = self, timeout = 15})
```

Todas las operaciones asíncronas admiten `rc.metodo(params, callback, options)` o `rc.metodo(callback, options)` si no necesitan parámetros. También se puede llamar a `rc.request(nombre, params, callback, options)`. Los parámetros se pasan por nombre en una tabla. Los campos con `?` en esta guía son opcionales. Usa únicamente los nombres y los tipos documentados. Omite las claves sin valor. Los arrays son densos, con índices Lua desde 1. Usa `Json.null` cuando una entrada deba enviarse como nula.

- El callback recibe `(result, errorMessage, errorCode)`. Un resultado `nil` puede ser válido. Comprueba el código de error. Una operación sin datos devuelve normalmente `true` al invocar la API nativa. Una actualización de atributos puede tardar en llegar al servidor.
- Las llamadas devuelven un `NativeCall` de JasperEngine, con `id`, `cancel()`, resultado y datos de error. El plugin usa el hilo principal nativo y el puente entrega respuestas y eventos al hilo del juego. En un entorno sin plugin, devuelve `nil` y llama al callback inmediatamente con `unavailable`.
- `options.owner` vincula la espera a la vida de un script, escena u objeto. `options.timeout` se mide en segundos reales. Cancelar la espera no revoca una transacción de tienda. Para pagos usa un controlador persistente y una escucha de `purchaseCompleted`. No impongas un timeout corto a las hojas nativas.
- Los objetos se basan en los diccionarios de [Hybrid Common 21.9.1](https://github.com/RevenueCat/purchases-hybrid-common/tree/21.9.1). La fachada sustituye los nulos de respuesta por `nil`. Las fechas `*Millis` son milisegundos desde la época Unix. Los campos específicos de tienda pueden faltar.
- [Cobertura por plataforma y pruebas](COVERAGE.md). Las llamadas de iOS o Android que no existan en la otra plataforma devuelven `unsupported` después de configurar.

## Funciones locales y síncronas

| Función | Resultado |
| --- | --- |
| `rc.isAvailable()` | Existencia del puente `JasperRevenueCat.dispatch`. |
| `rc.platform()` | `"android"`, `"ios"` o `nil`. |
| `rc.isConfigured()` | Booleano obtenido de la instancia de Purchases. |
| `rc.supports(name)` | La compilación de esa plataforma implementa la operación asíncrona. No comprueba elegibilidad, país ni permisos. |
| `rc.hasEntitlement(info, id)` | Exige `info.entitlements.active[id].isActive == true`. Aplica aparte tu política de verificación. |
| `rc.packageParams(pkg)` | Argumentos de `purchasePackage` con el contexto original y `expectedProductIdentifier` si hay producto. |
| `rc.productParams(product)` | Argumentos de `purchaseProduct` a partir de `identifier` y `productCategory`. Un producto sin categoría conocida exige elegir el tipo. |
| `rc.subscriptionOptionParams(option)` | Argumentos de `purchaseSubscriptionOption` usando `productId` e `id`. |
| `rc.paywallParams(offering, entitlement?)` | ID de oferta y contexto de su primer paquete. Para `presentPaywallIfNeeded` pasa el identificador de acceso como segundo argumento. Se puede ampliar con opciones de UI. |
| `rc.transactionKey(result)` | Clave estable de la transacción directa o `nil` si no existe. Nunca fabrica una clave desde el SKU, el tiempo o el historial. |
| `rc.on(name, handler, owner?)` y `rc.off(token)` | Alta y baja de una escucha. `handler(payload)` recibe el valor del evento. Sin plugin el alta devuelve `nil`. |

## Inicio y configuración

`configure` recibe una tabla por proceso. Devuelve el mismo estado que `getState`. Los nombres de campos de configuración y compra se validan para evitar que un error de escritura cambie la identidad o la oferta. Las claves y los ID no forman parte del binario del plugin. [Configuración oficial](https://www.revenuecat.com/docs/getting-started/configuring-sdk).

| Opción | Uso |
| --- | --- |
| `apiKey` | Clave pública del SDK de la app y tienda. `appl_`, `goog_`, `amzn_`, `galx_` o `test_` en desarrollo. |
| `appUserID?` | ID estable y único de hasta 100 caracteres. Se rechazan [IDs bloqueados por RevenueCat](https://www.revenuecat.com/docs/customers/identifying-customers#blocked-app-user-ids), valores con barra o nulo y cadenas vacías. Omítelo para empezar con identidad anónima. |
| `purchasesAreCompletedBy?` | `REVENUECAT` por defecto. `MY_APP` solo si el juego ya controla el ciclo de compra nativo y finaliza las transacciones. |
| `autoSyncPurchases?` | `true` por defecto. Desactivarlo cambia la sincronización de compras anteriores. |
| `verificationMode?` | `INFORMATIONAL` o `DISABLED` para la verificación de entitlements. Si se omite se delega en el SDK. |
| `deviceIdentifierCollectionMode?` | `MANUAL_ONLY` por defecto en este plugin. También `FUNCTIONAL` o `AUTOMATIC`. En Android Hybrid Common trata `FUNCTIONAL` como manual. |
| `adTrackingEnabled?` | Activa el ad tracker nativo. Valor inicial `true`. El plugin no inicializa redes publicitarias ni muestra anuncios. |
| `logLevel?`, `diagnosticsEnabled?` | Nivel de logs y diagnósticos de RevenueCat. Mantén los diagnósticos desactivados si no los necesitas. |
| `trackedEvents?`, `debugEvents?` | Reenvío opcional de eventos de RevenueCat. El segundo es de Android. |
| `preferredLocale?` | Idioma preferido de la UI, por ejemplo `es-ES`. |
| `shouldShowInAppMessagesAutomatically?` | Permite la presentación automática de mensajes de la tienda. |
| `iamEnabled?` | Activa IAM experimental para proyectos que lo tengan habilitado. |
| `store?` | Android. `PLAY_STORE` por defecto, `AMAZON` o `GALAXY`. |
| `galaxyBillingMode?` | Android Galaxy. `PRODUCTION`, `TEST` o `ALWAYS_FAIL`. Requiere el módulo opcional. |
| `pendingTransactionsForPrepaidPlansEnabled?` | Android. Habilitar solo si el juego sabe manejar pagos pendientes. |
| `storeKitVersion?` | iOS. `DEFAULT`, `STOREKIT_1` o `STOREKIT_2`. Las opciones exclusivas de StoreKit 2 requieren un entorno compatible. |
| `networkTimeout?`, `storeKit1Timeout?` | iOS. Segundos positivos para las peticiones de red y StoreKit 1. RevenueCat aplica un mínimo de 5 segundos. Son independientes de `options.timeout`. |
| `introEligibilityWarmupPriority?` | iOS, experimental. Prioridad de precarga de elegibilidad inicial. `USER_INITIATED` por defecto, `HIGH`, `MEDIUM`, `LOW`, `UTILITY` o `BACKGROUND`. |
| `shouldShowPriceConsent?` | iOS. `true` por defecto. Si se aplaza la hoja, llama a `showPriceConsentIfNeeded` cuando proceda. |
| `userDefaultsSuiteName?`, `keychainAccessGroup?` | iOS. Contenedores ya configurados y autorizados en la app. |
| `useExternalPurchaseCustomLinks?`, `enableExternalPurchasesInSimulator?` | iOS. Opciones de enlaces externos del SDK. No otorgan permisos de tienda. |

| Operación | Parámetros | Devuelve o hace |
| --- | --- | --- |
| `getState` | `{}` | `platform`, `version` del puente, `frameworkVersion`, `isConfigured`, `logLevel`. Al configurar añade `appUserID`, `isAnonymous`, `preferredLocale?`, `adTrackingEnabled`, `purchasesAreCompletedBy` y `store` en Android o `isSandbox` en iOS. |
| `setLogLevel` | `level` | `VERBOSE`, `DEBUG`, `INFO`, `WARN` o `ERROR`. Se puede llamar antes de configurar. |
| `setVerboseLogs` | `enabled` | iOS. Incluye información de ubicación de código en el registro nativo. Evita el registro detallado en producción. |
| `checkSDKHealth` | `{}` | iOS Debug. Solicita el diagnóstico de RevenueCat. Devuelve `true` si pasa, incluso con avisos, o `diagnostics_failed`. Para versiones antiguas conserva el chequeo de compatibilidad. |
| `getSDKHealthReport` | `{}` | iOS Debug con `healthDiagnostics = "REPORT"`. Devuelve el informe de configuración, incluso cuando contiene un fallo. Consulta [cómo activar y leer el diagnóstico](../INTEGRATION.md#diagnóstico-de-revenuecat-en-ios). |
| `setLogHandler` | `enabled` | Instala o retira el evento `log` y restaura el handler previo. No registres datos de compradores en logs. |
| `setProxyURL`, `getProxyURL` | `url?` para set | Antes de configurar. Solo HTTPS sin credenciales de URL, omite `url` para quitarlo. Usa exclusivamente un endpoint de confianza indicado por RevenueCat. El getter admite `nil`. |
| `canMakePayments` | `features?` | Booleano. Android acepta una lista de índices de BillingFeature, 0 suscripciones, 1 cambios de plan, 2 confirmación de precio. iOS ignora la lista. |
| `setTrackedEvents`, `setDebugEvents` | `enabled` | Activa o desactiva los eventos correspondientes. Debug solo en Android. |
| `setAdTrackingEnabled` | `enabled` | Cambia el estado del ad tracker nativo. |
| `overridePreferredLocale` | `locale?` | Aplica el idioma de la UI. Omite el campo para volver al sistema. |
| `setPurchasesAreCompletedBy` | `value` | `REVENUECAT` o `MY_APP`. Coordina el cambio con el gestor de pagos del juego. |
| `setAllowSharingStoreAccount` | `enabled` | API obsoleta. Conservada para proyectos que usan la configuración antigua de transferencias. Para apps nuevas configura el [comportamiento de restauración](https://www.revenuecat.com/docs/projects/restore-behavior). |
| `getStorefront` | `{}` | `countryCode` y en iOS `identifier`, o `nil` si no se puede obtener. |
| `getStorefrontLocale` | `{}` | Identificador de idioma o región de la tienda cuando está disponible. Experimental. iOS 16 o posterior. |
| `isSandbox` | `{}` | iOS. Booleano de Purchases. Para conocer el entorno de un entitlement usa su propio `isSandbox`. |

En iOS, `getSDKHealthReport` devuelve `{status, projectId?, appId?, products, offerings, warnings?, error?}`. Comprueba `status = "healthy"`, `"unhealthy"` o `"unknown"` y lee los avisos o el fallo incluso si la llamada terminó sin error del puente. `warnings` y `error` contienen objetos con `code` y, si procede, detalles de productos, ofertas o bundle ID. Los códigos de diagnóstico son `invalidAPIKey`, `noOfferings`, `notAuthorizedToMakePayments`, `invalidBundleId`, `invalidProducts`, `offeringConfiguration` y `unknown`. El informe no expone el error de red subyacente.

Cada producto incluye `identifier`, `title?`, `status` y `description`. Cada oferta incluye `identifier`, `status` y `packages`. Los paquetes añaden `productIdentifier` y `productTitle?` a los datos del producto. En la guía de [instalación](../INTEGRATION.md#diagnóstico-de-revenuecat-en-ios) se explican el modo Debug y las API obsoletas.

## Identidad y acceso

| Operación | Parámetros | Respuesta |
| --- | --- | --- |
| `getAppUserID`, `isAnonymous` | `{}` | ID actual o booleano, respectivamente. |
| `logIn` | `appUserID` | `{customerInfo, created}`. Puede asociar la identidad anónima anterior. |
| `logOut` | `{}` | CustomerInfo del nuevo usuario anónimo. No llames a logOut para una cuenta anónima existente. |
| `logInWithIdentity` | `identity = {source, token, email?}` | IAM experimental. `source` acepta `apple`, `google`, `oidc` o `firebase`. Android admite además `facebook` con `email` opcional. En [iOS con Hybrid Common 21.9.1](https://github.com/RevenueCat/purchases-hybrid-common/blob/21.9.1/ios/PurchasesHybridCommon/PurchasesHybridCommon/CommonFunctionality%2BAuthentication.swift#L114) Facebook devuelve `rc_24`. Devuelve CustomerInfo al iniciar sesión. Nunca registres un token. |
| `getCurrentAccessToken` | `{}` | IAM. Token sensible o `nil`, solo a petición explícita. |
| `setAuthenticationListener` | `enabled` | IAM. Activa `authenticationError` y `accessTokenUpdated`. |
| `getCustomerInfo` | `fetchPolicy?` | CustomerInfo. `CACHED_OR_FETCHED` por defecto, `CACHE_ONLY`, `FETCH_CURRENT` o `NOT_STALE_CACHED_OR_CURRENT`. |
| `invalidateCustomerInfoCache` | `{}` | Invalida la caché. Para una lectura fresca explícita usa `FETCH_CURRENT`. |
| `restorePurchases` | `{}` | CustomerInfo. Invoca esta operación desde un botón de restaurar. Puede solicitar autenticación de tienda. |
| `syncPurchases` | `{}` | CustomerInfo tras sincronizar. Úsalo en migraciones o cuando tengas un motivo explícito para sincronizar. |

Conserva `iamEnabled` desactivado para el flujo habitual con un ID propio. Si el proyecto usa IAM, inicia la sesión mediante `logInWithIdentity` con las credenciales del proveedor y sigue el estado de autenticación. Con IAM desactivado la llamada de identidad OIDC devuelve `rc_23` en [Android](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/identity/IdentityManager.kt#L227) y `rc_24` en [iOS](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Authentication/Authentication.swift#L237). El gasto de moneda sin IAM devuelve `rc_24` en ambas plataformas. Se han verificado estos rechazos en los hosts aislados.

`CustomerInfo` incluye `entitlements.active`, `entitlements.all`, `entitlements.verification`, `activeSubscriptions`, `allPurchasedProductIdentifiers`, `nonSubscriptionTransactions`, `originalAppUserId`, `requestDate`, `requestDateMillis`, fechas de vencimiento y `managementURL` cuando existe. Los entitlements indican `isActive`, `willRenew`, `productIdentifier`, `periodType`, `isSandbox` y fechas, entre otros campos. Trata una actualización como una instantánea completa. La caché puede ser anterior a la hora real. Los listeners no constituyen un canal de notificaciones push. [CustomerInfo](https://www.revenuecat.com/docs/customers/customer-info) y [restauraciones](https://www.revenuecat.com/docs/getting-started/restoring-purchases).


## Catálogo, segmentación y productos

| Operación | Parámetros | Respuesta |
| --- | --- | --- |
| `getOfferings` | `{}` | `{current?, all}`. `all` está indexado por identificador. |
| `getCachedOfferings` | `{}` | iOS. Caché local con el mismo formato o `nil`. |
| `getCurrentOfferingForPlacement` | `placementIdentifier` | Una Offering directa o `nil`. Hay placements deliberadamente ocultos. |
| `syncAttributesAndOfferingsIfNeeded` | `{}` | Offerings tras la sincronización que decida RevenueCat. Las llamadas están sujetas a las políticas de caché y frecuencia del SDK. |
| `getProducts` | `productIdentifiers = {id1, id2, ...}, type` | Array de StoreProduct disponibles. Usa `SUBS` o `INAPP`. En iOS StoreKit resuelve los identificadores sin filtrar por tipo. No supongas que devuelve todos ni en el mismo orden. |
| `checkTrialOrIntroductoryPriceEligibility` | `productIdentifiers` | Por producto, `{status, description}`. 0 desconocido, 1 no elegible, 2 elegible, 3 sin oferta inicial. En Android la capa híbrida siempre devuelve 0. Lee `subscriptionOptions` y sus fases. |

Una Offering contiene `identifier`, `serverDescription`, `metadata`, `availablePackages`, posibles accesos como `monthly`, `annual`, `lifetime` y `webCheckoutUrl?`. Cada Package incluye `identifier`, `packageType`, `product` y `presentedOfferingContext`. Un producto contiene `identifier`, `title`, `description`, `price`, `priceString`, `currencyCode`, `productType` y `productCategory`. Los productos de suscripción pueden añadir periodo, descuento inicial, fases y opciones según la tienda.

Muestra `priceString`. Los importes o textos de `metadata` son datos del catálogo, nunca la prueba de un cobro. Mantén juntos el objeto mostrado y la decisión de compra. El contexto incluye `offeringIdentifier`, `placementIdentifier?` y `targetingContext? = {revision, ruleId}`. [Offerings y productos](https://www.revenuecat.com/docs/getting-started/displaying-products) y [placements](https://www.revenuecat.com/docs/tools/targeting/placements).

## Compras

| Operación | Campos necesarios | Selección |
| --- | --- | --- |
| `purchasePackage` | `packageIdentifier` y `presentedOfferingContext` o `offeringIdentifier`, `expectedProductIdentifier?` | Usa `rc.packageParams(pkg)` para conservar la selección de RevenueCat. Con el ID de oferta solo no hay información de segmentación. |
| `purchaseProduct` | `productIdentifier` y `type = "INAPP"` o `"SUBS"` | Producto de tienda. Admite `presentedOfferingContext?`. En iOS ese contexto requiere un paquete único para el producto en la oferta elegida. |
| `purchaseSubscriptionOption` | `productIdentifier`, `optionIdentifier` | Google Play. Usa `rc.subscriptionOptionParams(option)` con la opción devuelta por la tienda. Admite `presentedOfferingContext?`. En otras tiendas de Android, incluido Test Store, [Hybrid Common devuelve `rc_0`](https://github.com/RevenueCat/purchases-hybrid-common/blob/21.9.1/android/hybridcommon/src/main/java/com/revenuecat/purchases/hybridcommon/common.kt#L649). |

Antes del pago, el puente resuelve el paquete y compara su producto con `expectedProductIdentifier`. Usa el identificador completo de `pkg.product.identifier`, con su plan en Google Play cuando exista. Si falta el paquete o cambió el producto, `product_unavailable` indica que debes refrescar la oferta y pedir una nueva confirmación. La comparación protege la selección del SKU. El precio y la elegibilidad pueden cambiar para un mismo SKU y se confirman en la tienda.

Una **compra correcta** devuelve `{customerInfo, productIdentifier, transaction}`. La transacción incluye `productIdentifier`, `transactionIdentifier?`, `purchaseDate`, `purchaseDateMillis`, `deduplicationKey?` y en una compra directa de iOS `quantity`. En Google Play una orden puede no tener identificador. Si la tienda no devuelve un identificador aprovechable, detén el abono y reconcilia el estado. Un error o una compra pendiente nunca otorgan saldo.

`rc.transactionKey(result)` devuelve `ios:transaction:<id>` en iOS. En Android prefiere `android:token:<sha256>` y, si falta el token, `android:order:<id>`. El token y la firma de Android no se incluyen en el resultado por defecto. El evento `purchaseCompleted` usa la misma clave. El historial de `nonSubscriptionTransactions` puede tener identificadores de RevenueCat distintos. [Compras](https://www.revenuecat.com/docs/getting-started/making-purchases) y [límites de la restauración de consumibles](https://www.revenuecat.com/docs/known-store-issues/play-billing-library/restore-consumable-purchases-bc8).

### Opciones de Android

- `googleBasePlanId` selecciona el plan base de una suscripción en `purchaseProduct`. Si tienes una oferta concreta usa la opción de suscripción devuelta por RevenueCat.
- `googleOldProductId` designa la suscripción que se sustituye. Con ella se puede especificar `storeReplacementMode` con `WITHOUT_PRORATION`, `WITH_TIME_PRORATION`, `CHARGE_FULL_PRICE`, `CHARGE_PRORATED_PRICE` o `DEFERRED`. La alternativa antigua `googleReplacementMode` recibe el entero oficial de Play, 1, 2, 3, 5 o 6. Elige un solo modo. La tienda determina las combinaciones permitidas.
- `googleIsPersonalizedPrice` es un booleano. Pasa el valor que corresponda a la oferta presentada.
- Solo para suscripciones de Google Play, `addOnPackages` acepta una lista de argumentos `rc.packageParams(pkg)`, `addOnStoreProducts` entradas `{productIdentifier, type = "SUBS"}` con ID completo y `addOnSubscriptionOptions` entradas `{productIdentifier, optionIdentifier}`. Al seleccionar una opción usa el ID de producto sin sufijo de plan. Se permiten hasta 49 complementos en total, con productos distintos y el mismo periodo de renovación que la base. Si falta un complemento no se inicia una compra parcial. Reconcilia todos los accesos del resultado. La transacción identifica el primer producto. Consulta las [reglas de RevenueCat](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/utils/PurchaseParamsValidator.kt).
- `includeStoreDetails = true` solicita que el callback incluya `purchaseToken`, `originalJson` y `signature` cuando existan. En Amazon incluye también `transactionIdentifier` cuando es el mismo recibo. Estos datos son sensibles. El evento global los omite.
- `getAmazonLWAConsentStatus({})` devuelve el booleano de consentimiento de Login with Amazon cuando esté disponible. `syncAmazonPurchase` recibe `productIdentifier`, `receiptID`, `amazonUserID`, `purchaseTimeMillis`, `isoCurrencyCode?` y `price?`. Solo Amazon. Confirma la invocación del SDK, sin prometer la entrega.

### Ofertas, pagos y reembolsos de Apple

Las consultas de oferta admiten `{productIdentifier = id}` o los parámetros de `rc.packageParams(pkg)`. Para comprar con oferta añade **una sola** opción a los argumentos de compra. Si deja de ser elegible, solicita una nueva oferta y vuelve a mostrar los términos antes de comprar.

| Operación | Parámetros o resultado |
| --- | --- |
| `getPromotionalOffer` | Añade `discountIdentifier`. Devuelve `identifier`, `timestamp` y `signedDiscountHandle`. `includeStoreDetails = true` añade los datos de firma de la capa híbrida. |
| `getEligiblePromotionalOffers` | Devuelve la lista de ofertas firmadas elegibles. Los handles son locales, de un uso y ligados a la identidad y al producto. Se invalidan al cambiar de cuenta o renovar el conjunto de firmas. |
| `getEligibleWinBackOffers` | iOS 18 o posterior. Lista de descuentos elegibles con `identifier`, precio, duración y ciclos. Se vuelve a comprobar al comprar. |
| `getMultiSeatInfo` | Experimental, iOS 27.3. Parámetros de paquete o producto. Devuelve `supportsMultiSeatPurchase` y `priceTiers` con `minimumSeats`, `maximumSeats?`, `pricePerSeat` en texto decimal, `localizedPricePerSeatString` y `currencyCode?`. |
| `presentMultiSeatInvitationSheet` | Experimental, iOS 27.3. Parámetros de paquete o producto. Presenta la hoja de invitaciones del sistema. |
| `presentCodeRedemptionSheet` | `{}`. Muestra la hoja de códigos. Observa los cambios de CustomerInfo. |
| `completePromotedPurchase` | `{requestId, proceed}`. Resuelve una sola vez el evento `promotedPurchase`. Si se rechaza devuelve `false`. Si se acepta devuelve la compra. |
| `setSimulatesAskToBuyInSandbox` | `{enabled}`. Solo pruebas de StoreKit. |
| `showPriceConsentIfNeeded` | `{}`. Solicita el consentimiento de precio aplazado, cuando corresponde. |
| `recordPurchase` | `{productIdentifier}`. Para cobros gestionados por la app. Hybrid Common busca la última transacción de StoreKit 2 para ese producto y devuelve su diccionario o `nil`. No concede un saldo automáticamente. |
| `beginRefundRequestForProduct` | `{productIdentifier}`. Abre la solicitud de reembolso. |
| `beginRefundRequestForEntitlement` | `{entitlementIdentifier}`. Abre la solicitud para el acceso. |
| `beginRefundRequestForActiveEntitlement` | `{}`. Requiere que el SDK pueda determinar el entitlement activo. |

Una solicitud de reembolso enviada no implica que Apple haya aprobado el reembolso. Actualiza el acceso según CustomerInfo.

Las compras de iOS admiten `signedDiscountHandle`, el selector anterior `signedDiscountTimestamp` si identifica una sola firma, `winBackOfferID` o `introductoryOfferEligibilityJWS` para StoreKit 2. El JWS debe proceder de una fuente de confianza. `quantity` acepta de 1 a 10, con valores mayores que 1 solo para consumibles. Los ejemplos están en [flows.lua](../examples/flows.lua).

Las suscripciones con varias plazas en StoreKit 2 admiten `seats` como entero positivo, incompatible con `quantity`, y `suppressStoreMultiSeatInvitationSheet` como booleano. [RevenueCat exige Xcode 27.3](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift) y al menos iOS 16 para las opciones de compra. El puente rechaza estas opciones en compiladores anteriores, sin iniciar un pago. Test Store no admite esta modalidad.


## Paywalls y Customer Center

| Operación | Uso y resultado |
| --- | --- |
| `presentPaywall` | Presenta el paywall del offering actual o el indicado. El callback recibe `{result}` al terminar. |
| `presentPaywallIfNeeded` | Añade `requiredEntitlementIdentifier`. Si el usuario ya tiene permiso se obtiene `NOT_PRESENTED`. |
| `presentCustomerCenter` | Presenta Customer Center. En iOS acepta `displayCloseButton?`. Se completa al cerrar. |
| `showPaywallView` | Inserta una vista hija. Devuelve `{kind = "paywall"}` o `{kind = "footer"}` al montarla. |
| `showCustomerCenterView` | Inserta Customer Center. Devuelve `{kind = "customerCenter"}`. |
| `setViewFrame` | `frame = {x, y, width, height}` como campos con nombre. Cambia el rectángulo de la vista. |
| `dismissView` | Quita la vista incrustada y cancela las solicitudes pendientes. Devuelve si había una vista. |
| `resolvePaywallApproval` | `{requestId, proceed}`. Continúa o rechaza una compra nativa del paywall con confirmación previa. |
| `resolvePaywallRequest` | `{requestId, result, errorMessage?}`. Resuelve una compra o restauración personalizada con `SUCCESS`, `CANCELLATION` o `ERROR`. |
| `presentPaywallPreview` | `{url}`. Pasa un enlace de previsualización admitido a RevenueCat. Devuelve si se pudo procesar. Limita la herramienta a enlaces de desarrollo de confianza. |
| `trackCustomPaywallImpression` | `paywallId?`, `offeringId?`, `presentedOfferingContext?`. Admite también los argumentos de `rc.paywallParams`. Invoca al mostrar un paywall propio. |
| `showManageSubscriptions` | Abre la gestión de suscripciones de la tienda. Refresca el acceso al volver al juego. |
| `showInAppMessages` | `types?` es una lista. `BILLING_ISSUES` sirve en ambas plataformas. En iOS también `PRICE_INCREASE_CONSENT`, `GENERIC` y `WIN_BACK_OFFER` según versión. Requiere iOS 16 o posterior. |

Los resultados de presentación son `NOT_PRESENTED`, `CANCELLED`, `ERROR`, `PURCHASED` o `RESTORED`. Los estados de UI deben contrastarse con CustomerInfo. Para conceder un consumible desde la UI se necesita la transacción de `paywallPurchaseCompleted`. El resultado modal no equivale a una transacción.

**Selección y diseño.** Usa `rc.paywallParams(offer)`, `displayCloseButton?`, activado por defecto, y `customVariables?` con claves de texto y valores string, booleano o número. Las variables sirven para presentaciones que estén configuradas para consumirlas. El SDK controla el diseño. En el modal iOS también se admiten `presentationMode` con `fullScreen`, `pageSheet`, `sheet`, `formSheet` o `automatic`, `fontName`, `shouldBlockTouchEvents` y la opción anterior `useFullScreenPresentation`. En el modal Android, `androidFontResource` nombra una fuente incluida en `res/font` sin extensión. Consulta [paywalls](https://www.revenuecat.com/docs/tools/paywalls/displaying-paywalls) y [Customer Center](https://www.revenuecat.com/docs/tools/customer-center/customer-center-integration).

**Vista incrustada.** Pasa `frame = {x = 0, y = 0.1, width = 1, height = 0.9}` en proporciones del contenedor nativo, origen arriba a la izquierda. Se exige un rectángulo positivo dentro de 0…1. Por defecto cubre todo el contenedor. Solo puede haber una vista. Ciérrala al salir de la escena y antes de cambiar de identidad. `footer = true` selecciona el footer de plantillas originales, sin variables ni lógica de compra personalizada. En Android admite `condensed`. Un footer necesita un rectángulo adecuado a su contenido.

**Aviso previo de la plantilla.** Registra `paywallPurchaseInitiated` antes de llamar a `showPaywallView` con `interceptPurchaseInitiation = true`. Cuando RevenueCatUI consulta al delegado, el plugin espera una respuesta única a `resolvePaywallApproval`. Si no contestas en `approvalTimeout` segundos (1–300, 30 por defecto) o cierras la vista, rechaza esa solicitud. Un ID caducado devuelve `expired`. La fachada rechaza parámetros de presentación desconocidos con `bad_args`.

**Autorización obligatoria.** Usa botones propios y espera una decisión afirmativa antes de llamar a `purchasePackage`. El [ejemplo Store](../examples/store.lua) admite `config.authorize`. El aviso de RevenueCatUI solo cubre las compras que consultan al delegado. En iOS, carga antes la oferta con `getOfferings` o `getCurrentOfferingForPlacement`. El plugin rechaza ofertas sin plantilla conocida al solicitar la interceptación. Si una plantilla no se puede representar, RevenueCatUI puede mostrar su [vista predeterminada](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/RevenueCatUI/Views/DefaultPaywall/DefaultPaywallView.swift#L194), que inicia la compra sin avisar al delegado. Consulta [límites de la interfaz](LIMITS.md).

**Compra personalizada.** Configura Purchases con `purchasesAreCompletedBy = "MY_APP"` únicamente si el juego ya controla la finalización de pagos. Monta entonces `showPaywallView` con `customPurchaseLogic = true` y registra los eventos `paywallPurchaseRequested` y `paywallRestoreRequested` antes de montar la vista. Resuelve cada petición con `resolvePaywallRequest`. El SDK nativo solo invoca los manejadores personalizados en ese modo.

El puente rechaza una combinación incompatible antes de presentar la vista. No cambies el responsable del pago durante una compra o presentación. En Android el modal puede pausar el hilo del juego, por lo que estos dos contratos interactivos usan la vista incrustada. En modo `MY_APP` usa la vista con manejadores en lugar del modal o footer.

## Checkpoints experimentales

`presentCheckpoint` recibe `identifier`, `callId?`, `customVariables?`, `presentationMode?` (`DEFAULT`, `MODAL_SHEET` o `MODAL_FULL_SCREEN`), `useCustomPaywallPresenter?` y `hasErrorDialogFactory?`. El identificador comienza por una letra ASCII, admite letras ASCII, cifras, guion y guion bajo, hasta 255 caracteres. Requiere que el proyecto de RevenueCat soporte el flujo. Asigna un `callId` string único si vas a desvincularlo. Por defecto se usa el ID de NativeCall convertido a string. El callback de paso incluye `customer` y un `flow` opcional. Se admite un checkpoint activo a la vez. Termínalo o desvincúlalo antes de cambiar de identidad o de responsable de pagos.

El [contrato híbrido](https://github.com/RevenueCat/purchases-hybrid-common/blob/21.9.1/ios/PurchasesHybridCommon/PurchasesHybridCommonUI/Checkpoints/CheckpointProxy.swift#L95) notifica el paso del checkpoint. Algunas salidas de la UI nativa pueden finalizar sin esa notificación. Solo para `presentCheckpoint` la fachada aplica `options.timeout = 300` segundos si lo omites. Puedes elegir otro plazo o usar `0` para dejar la espera a cargo de tu controlador. Vincula `options.owner` a la escena. El puente desvincula las solicitudes canceladas al comprobar el estado de su propietario una vez por segundo.

- Atiende `checkpointPaywallRequested` cuando eliges el presentador personalizado. Tras cerrar la UI llama a `completeCheckpointPaywall({requestId = id, result = outcome})`, donde el resultado es `CONTINUED`, `CLOSED` o `NAVIGATED_BACK`. El último resultado finaliza la espera original con `checkpoint_back`. Los otros dos dejan la decisión a RevenueCat tras sincronizar la compra.
- Atiende `checkpointErrorRequested` si defines el diálogo de error. `resolveCheckpointError` recibe `requestId` y `outcome?`. Usa `{type = "useDefault"}`, `{type = "suppress"}` o `{type = "show", dialog = {message = text, buttonTitle = label}}`.
- `detachCheckpoint` recibe `callId` y opcionalmente `activePaywallRequestId`. Devuelve `false` si no coincide la llamada o la presentación. Al desvincular devuelve `true` y la llamada original termina con `detached` si aún tenía receptor. El ID de presentación conservado debe completarse tras cerrar la UI. Las respuestas duplicadas o a un ID desconocido devuelven `expired`.

## Compras web y monedas virtuales

- `isWebPurchaseRedemptionURL({url = link})` valida si el SDK reconoce el enlace. Gestiona los enlaces universales o intent filters en la app. Entrega la URL original a `redeemWebPurchase` y evita registrarla.
- `redeemWebPurchase({url = link})` devuelve un objeto con `result`. Comprueba `SUCCESS` y `customerInfo`. También existen `ERROR` con datos de error, `PURCHASE_BELONGS_TO_OTHER_USER`, `INVALID_TOKEN` y `EXPIRED` con `obfuscatedEmail` cuando procede.
- `getVirtualCurrencies` devuelve `{all = {[code] = {balance, name, code, serverDescription?}}}`. `getCachedVirtualCurrencies` lee la caché o devuelve `nil`. `invalidateVirtualCurrenciesCache` fuerza una nueva lectura en la siguiente petición.
- `spendVirtualCurrencies` envía `{amounts = {GOLD = 5}, reference = id}`. Importes enteros positivos por código. `reference` es opcional, sin garantía de idempotencia. Requiere IAM habilitado y acceso a la API experimental nativa. El resultado es el saldo devuelto por el SDK. No reintentes a ciegas si se interrumpe la red. [Configuración de monedas](https://www.revenuecat.com/docs/offerings/in-app-currency).

Para un mismo producto elige un único sistema de saldo. No sumes el abono local de un SKU si RevenueCat ya acredita su moneda.


## Perfil y atribución

`setAttributes({attributes = {level = "12", oldTag = Json.null}})` pasa un diccionario plano. Los valores son cadenas o `Json.null` para eliminar. `getAttributesForCurrentUser` devuelve los atributos legibles por el cliente, normalmente de este dispositivo, con `key`, `value` y `lastUpdatedDate`. No los uses como prueba de propiedad de un producto. `syncAttributesAndOfferingsIfNeeded` sirve para volver a segmentar tras cambios.

Los siguientes setters aceptan `{value = text}` o `{clear = true}`. Usa solo los que correspondan a integraciones habilitadas y con permiso de la persona.

| Grupo | Operaciones |
| --- | --- |
| Cuenta y notificaciones | `setEmail`, `setPhoneNumber`, `setDisplayName`, `setPushToken` |
| Medición y analítica | `setAdjustID`, `setAppsflyerID`, `setFBAnonymousID`, `setMparticleID`, `setCleverTapID`, `setKochavaDeviceID`, `setMixpanelDistinctID`, `setFirebaseAppInstanceID`, `setTenjinAnalyticsInstallationID` |
| Mensajería y proveedores | `setOnesignalID`, `setOnesignalUserID`, `setAirshipChannelID`, `setPostHogUserID`, `setAirbridgeDeviceID`, `setSingularDeviceID` |
| Campaña | `setMediaSource`, `setCampaign`, `setAdGroup`, `setAd`, `setKeyword`, `setCreative` |
| SolarEngine | `setSolarEngineDistinctID`, `setSolarEngineAccountID`, `setSolarEngineVisitorID` |
| [Amplitude](https://www.revenuecat.com/docs/integrations/third-party-integrations/amplitude) | `setAmplitudeUserID`, `setAmplitudeDeviceID`. Usan los setters de iOS y los atributos reservados del SDK Android. |

`setAppsFlyerConversionData` y `setAppstackAttributionParams` reciben `{data = providerFields}` con los campos que entregue el proveedor. Appstack devuelve Offerings actualizadas. `collectDeviceIdentifiers` invoca la recogida nativa permitida por la plataforma. `enableAdServicesAttributionTokenCollection` activa la atribución de Apple AdServices en iOS. Los permisos, el consentimiento y la configuración de los proveedores corresponden al juego. No actives la recogida para probar la integración.

## Eventos de publicidad y recompensas

El plugin transmite eventos a RevenueCat. La carga, visualización y verificación del anuncio pertenecen a los servicios configurados. Cada operación `track…` de esta sección recibe `{data = fields}`. Usa los valores reales de la integración. Los campos opcionales comunes son `placement` y `captureMethod`, manual por defecto.

| Operaciones | Campos de `data` |
| --- | --- |
| `trackAdDisplayed`, `trackAdOpened`, `trackAdLoaded` | `mediatorName`, `adUnitId`, `adFormat`, `impressionId`, `networkName?` |
| `trackAdRevenue` | Los campos anteriores más `revenueMicros` entero, `currency` y `precision`. |
| `trackAdFailedToLoad` | `mediatorName`, `adUnitId`, `adFormat`, `mediatorErrorCode?` numérico. |
| `trackAdRewardEarnedUnverified` | Los campos de impresión y `rewardVerificationEnabled?`. Un evento sin verificar no acredita saldo. |
| `trackRewardedAdPromptShown`, `trackRewardedAdPromptAccepted` | `mediatorName` y `adUnitId`. |

`getAdRewards({adUnitId = id})` consulta la recompensa configurada. Puede devolver `nil` o un objeto con `reward` y `moreRewards`. Para las monedas consulta `code` y `amount`. Para un acceso temporal consulta `identifier` y `durationSeconds`. `generateRewardVerificationToken({impressionId = id})` devuelve `customData`, `clientTransactionId` y `appUserID` para la verificación de una impresión real. `pollRewardVerification({clientTransactionId = id, trackingMetadata = metadata})` consulta el resultado. `trackingMetadata` es opcional. Comprueba `failed`, `reward` y `moreRewards` cuando estén presentes. El SDK distingue recompensas de tipo `virtual_currency` y `entitlement`. No registres credenciales ni concedas dos veces una recompensa ya aplicada por el proveedor.

## Eventos disponibles

```lua
local token = rc.on("customerInfoUpdated", function(info)
    updateAccess(rc.hasEntitlement(info, entitlementId))
end, self)
-- rc.off(token) al retirar la escucha
```

| Evento | Payload |
| --- | --- |
| `customerInfoUpdated` | CustomerInfo directamente. |
| `purchaseCompleted` | Resultado de compra directa más `method` y `callId`. Es independiente del propietario de la llamada, incluso si ya no existe la escena. Requiere que el proceso y la escucha sigan activos. |
| `purchasesError` | Error nativo mapeado con `method`, `callId`, `code`, `nativeCode` y posible `readableErrorCode`. El callback es la referencia para todos los fallos, incluidos los locales. |
| `promotedPurchase` | iOS. `requestId`, `productIdentifier`, `title` y `priceString`. Responde con `completePromotedPurchase`. |
| `trackedEvent`, `debugEvent`, `log` | Diccionario de la API nativa correspondiente. Requieren activar el reenvío. `debugEvent` solo en Android. Pueden incluir datos privados. |
| `authenticationError`, `accessTokenUpdated` | IAM. Código de autenticación o `{hasToken}`. No se publica el token. |
| `paywallPurchaseInitiated`, `paywallApprovalExpired` | Con confirmación previa, `{requestId, packageBeingPurchased}` y, si caduca, `{requestId}`. |
| `paywallPurchaseRequested`, `paywallRestoreRequested` | Compra personalizada. `requestId` y `packageBeingPurchased` solo para compra. |
| `paywallPurchaseStarted`, `paywallPurchaseCompleted` | Package seleccionado y resultado con `customerInfo` y `transaction`, respectivamente. |
| `paywallPurchaseCancelled`, `paywallPurchaseError` | Sin payload al cancelar. En caso de fallo, diccionario nativo de error. |
| `paywallRestoreStarted`, `paywallRestoreCompleted`, `paywallRestoreError` | Sin payload, CustomerInfo o error nativo. |
| `paywallInteraction`, `paywallWebCheckoutOpened`, `paywallURLOpened` | Diccionario de interacción, aviso sin datos o `{url}`. Trata los enlaces como sensibles. |
| `paywallDismissed`, `viewDismissed` | Resultado del modal `{result}`, o `{kind}` al retirar una vista incrustada. |
| `paywallSizeChanged` | `{width, height, unit}`. En vistas Android el tamaño del contenedor está en píxeles y en iOS la notificación de RevenueCat usa puntos. |
| `paywallExitOfferPresented` | iOS. Se va a presentar una oferta de salida. |
| `customerCenterDismissed`, `customerCenterManageSubscriptions` | Avisos sin payload. |
| `customerCenterRestoreStarted`, `customerCenterRestoreCompleted`, `customerCenterRestoreError` | Sin payload, CustomerInfo o error nativo. |
| `customerCenterFeedback`, `customerCenterManagementOption` | `{optionId}` o `{action, url?}`. |
| `customerCenterCustomAction` | `{actionId, purchaseIdentifier?}`. |
| `customerCenterPromotionalOffer` | `{offerId, customerInfo, transaction}`. |
| `customerCenterRefundStarted`, `customerCenterRefundCompleted` | iOS. `productIdentifier` y `status` al terminar. |
| `checkpointPaywallRequested`, `checkpointErrorRequested` | `callId`, `requestId` y `params` o `error`. |

## Errores y recuperación

| Código | Tratamiento |
| --- | --- |
| `user_cancelled` | Cierre voluntario de la compra o de una petición compatible. Permite volver a la tienda. |
| `payment_pending` | Espera el resultado definitivo de la tienda. No inicies otro cobro para resolver el pendiente. |
| `rc_<número>` | Código numérico de Purchases. Conserva el código sin guardar el error completo ni datos de perfil. |
| `bad_args` | Parámetro obligatorio ausente, tipo incorrecto, valor no permitido o conflicto entre campos. |
| `not_configured`, `already_configured` | Configura una vez y reutiliza la instancia. |
| `unsupported`, `unavailable`, `missing_dependency`, `test_store_disabled` | Comprueba plataforma, versión, dependencias y clave de entorno. |
| `busy`, `not_ready` | Espera la operación o cierra la interfaz anterior. Nunca reintentes un pago automáticamente. |
| `purchase_mode_mismatch` | Consulta `state.purchasesAreCompletedBy` en el callback de `getState`. La vista personalizada requiere `MY_APP` y el paywall sin manejadores requiere `REVENUECAT`. |
| `approval_unavailable` | iOS. Se pidió interceptar una oferta ausente de la caché o sin plantilla configurada. Carga la oferta y verifica su configuración. |
| `checkpoint_back`, `checkpoint_unavailable` | El presentador volvió atrás o el diálogo de error `flowCouldNotBeShown` se resolvió tras no poder mostrar el flujo. Se libera la espera original sin dar el checkpoint por superado. |
| `product_unavailable`, `offer_unavailable`, `identity_changed`, `expired` | Descarta el objeto caducado o no disponible. Carga de nuevo para el usuario activo. |
| `missing_transaction`, `exception`, `unknown`, `interrupted` | No otorgues el producto. Reconcilia antes de permitir otro intento. |
| `detached`, `cancelled`, `timeout` | Finalizó la espera. El SDK o la tienda pueden seguir trabajando. |

El puente también puede devolver sus propios errores de serialización, registro o hilo. Una pantalla cerrada puede suprimir su callback. Las compras, las restauraciones y los cambios de identidad comparten exclusión para impedir operaciones superpuestas. Las lecturas no bloquean la interfaz. Usa un solo gestor de cuenta y descarta respuestas de lectura antiguas tras un cambio de identidad.
