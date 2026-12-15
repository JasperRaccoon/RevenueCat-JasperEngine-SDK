# Inventario de las APIs nativas y Unity UI

Generado por `python3 tools/check.py --write`. La [matriz del puente](COVERAGE.md) enlaza cada operación con el código de Android e iOS y los casos directos. [Verificación de las fuentes](TESTING.md).

Cada fila corresponde a un nombre distinto en el archivo indicado. Se agrupan las sobrecargas y se enlaza la primera declaración detectada. Se incluyen propiedades públicas, opciones de construcción y nombres reservados por el proveedor en los archivos enumerados. El guion identifica una función interna, delegada o fuera de la variante móvil. Las equivalencias describen el punto de entrada Lua y no garantizan la elegibilidad de un usuario, la disponibilidad de la tienda ni una prueba real de pago.

La lista se extrae de las declaraciones de las clases y protocolos indicados. No cuenta todos los tipos auxiliares, métodos privados, extensiones externas o constructores como funciones de compra. Consulta también [las restricciones por plataforma](LIMITS.md).

## purchases-android 11.10.0

### Purchases.kt

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [adTracker](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L298) | `setAdTrackingEnabled` | También trackAd… y trackRewardedAd… |
| [allowSharingPlayStoreAccount](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1577) | `setAllowSharingStoreAccount` | Compatibilidad |
| [appUserID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L141) | `getAppUserID` | También configure y logIn |
| [attributesForCurrentUser](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1196) | `getAttributesForCurrentUser` |  |
| [authentication](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L149) | `logInWithIdentity` | También getCurrentAccessToken y setAuthenticationListener |
| [cachedVirtualCurrencies](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L839) | `getCachedVirtualCurrencies` |  |
| [canMakePayments](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1853) | `canMakePayments` |  |
| [close](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L740) | — | Ciclo de vida del singleton gestionado por el proceso |
| [collectDeviceIdentifiers](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1336) | `collectDeviceIdentifiers` |  |
| [configure](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1812) | `configure` |  |
| [createSupportTicket](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L978) | `presentCustomerCenter` | Interna de RevenueCatUI. Envío mediante la interfaz de soporte |
| [currentActivity](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L236) | — | Objeto del host Android |
| [currentConfiguration](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L101) | `getState` | Resumen sin clave ni objetos del host |
| [customerCenterListener](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L198) | `presentCustomerCenter` | Eventos customerCenter… |
| [debugEventListener](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L217) | `setDebugEvents` |  |
| [debugLogsEnabled](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1709) | `setLogLevel` | DEBUG o INFO |
| [fileRepository](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L292) | — | Estado, caché o implementación interna de RevenueCat |
| [finishTransactions](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L112) | `setPurchasesAreCompletedBy` | REVENUECAT o MY_APP |
| [frameworkVersion](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1765) | `getState` | frameworkVersion |
| [generateRewardVerificationToken](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L997) | `generateRewardVerificationToken` |  |
| [getAdRewards](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L310) | `getAdRewards` |  |
| [getAmazonLWAConsentStatus](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1650) | `getAmazonLWAConsentStatus` |  |
| [getCachedFontFamilyOrStartDownload](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1558) | — | Estado, caché o implementación interna de RevenueCat |
| [getCustomerInfo](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L756) | `getCustomerInfo` |  |
| [getNonSubscriptionSkus](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1631) | `getProducts` | INAPP |
| [getOfferings](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L504) | `getOfferings` |  |
| [getPackagesForPurchase](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L516) | `purchasePackage` | Resolución interna de paquetes y complementos |
| [getProducts](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L602) | `getProducts` |  |
| [getStorefrontCountryCode](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L334) | `getStorefront` | countryCode |
| [getStorefrontLocale](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L345) | `getStorefrontLocale` |  |
| [getSubscriptionSkus](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1615) | `getProducts` | SUBS |
| [getVirtualCurrencies](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L780) | `getVirtualCurrencies` |  |
| [internalCpManagerSlot](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L228) | — | Estado, caché o implementación interna de RevenueCat |
| [internalProductEntitlementMapping](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L272) | — | Estado, caché o implementación interna de RevenueCat |
| [internalSimulatedHostFailures](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1784) | — | Estado, caché o implementación interna de RevenueCat |
| [invalidateCustomerInfoCache](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L901) | `invalidateCustomerInfoCache` |  |
| [invalidateVirtualCurrenciesCache](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L827) | `invalidateVirtualCurrenciesCache` |  |
| [isAnonymous](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L278) | `isAnonymous` |  |
| [isConfigured](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1792) | `isConfigured` |  |
| [logHandler](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1734) | `setLogHandler` |  |
| [logIn](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L719) | `logIn` |  |
| [logLevel](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1720) | `setLogLevel` | Consultar con getState |
| [logOut](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L732) | `logOut` |  |
| [overridePreferredUILocale](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1602) | `overridePreferredLocale` |  |
| [parseAsWebPurchaseRedemption](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1674) | `isWebPurchaseRedemptionURL` | Usar la URL original en redeemWebPurchase |
| [platformInfo](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1700) | `configure` | El puente identifica JasperEngine y su versión |
| [pollRewardVerification](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1028) | `pollRewardVerification` |  |
| [preferredUILocaleOverride](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1590) | `overridePreferredLocale` |  |
| [proxyURL](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1772) | `setProxyURL` | Consultar con getProxyURL |
| [purchase](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L637) | `purchaseProduct` | También purchasePackage y purchaseSubscriptionOption en Android |
| [purchasePackage](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L684) | `purchasePackage` |  |
| [purchaseProduct](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L660) | `purchaseProduct` |  |
| [purchasesAreCompletedBy](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L123) | `setPurchasesAreCompletedBy` | También configure y getState |
| [redeemWebPurchase](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1659) | `redeemWebPurchase` |  |
| [removeUpdatedCustomerInfoListener](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L847) | `off` | Retira solo el receptor de Lua |
| [restorePurchases](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L706) | `restorePurchases` |  |
| [setAd](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1529) | `setAd` |  |
| [setAdGroup](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1520) | `setAdGroup` |  |
| [setAdjustID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1346) | `setAdjustID` |  |
| [setAirbridgeDeviceID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1406) | `setAirbridgeDeviceID` |  |
| [setAirshipChannelID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1289) | `setAirshipChannelID` |  |
| [setAppsFlyerConversionData](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1468) | `setAppsFlyerConversionData` |  |
| [setAppsflyerID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1356) | `setAppsflyerID` |  |
| [setAppstackAttributionParams](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1487) | `setAppstackAttributionParams` |  |
| [setAttributes](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1211) | `setAttributes` |  |
| [setCampaign](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1511) | `setCampaign` |  |
| [setCleverTapID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1386) | `setCleverTapID` |  |
| [setCreative](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1547) | `setCreative` |  |
| [setDisplayName](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1238) | `setDisplayName` |  |
| [setEmail](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1220) | `setEmail` |  |
| [setFBAnonymousID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1366) | `setFBAnonymousID` |  |
| [setFirebaseAppInstanceID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1299) | `setFirebaseAppInstanceID` |  |
| [setKeyword](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1538) | `setKeyword` |  |
| [setKochavaDeviceID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1396) | `setKochavaDeviceID` |  |
| [setMediaSource](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1502) | `setMediaSource` |  |
| [setMixpanelDistinctID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1259) | `setMixpanelDistinctID` |  |
| [setMparticleID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1376) | `setMparticleID` |  |
| [setOnesignalID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1269) | `setOnesignalID` |  |
| [setOnesignalUserID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1279) | `setOnesignalUserID` |  |
| [setPhoneNumber](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1229) | `setPhoneNumber` |  |
| [setPostHogUserId](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1319) | `setPostHogUserID` |  |
| [setPushToken](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1247) | `setPushToken` |  |
| [setSingularDeviceID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1446) | `setSingularDeviceID` |  |
| [setSolarEngineAccountId](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1426) | `setSolarEngineAccountID` |  |
| [setSolarEngineDistinctId](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1416) | `setSolarEngineDistinctID` |  |
| [setSolarEngineVisitorId](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1436) | `setSolarEngineVisitorID` |  |
| [setTenjinAnalyticsInstallationID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1309) | `setTenjinAnalyticsInstallationID` |  |
| [sharedInstance](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1750) | — | Singleton nativo. Comprobar isConfigured |
| [sharedInstanceOrNull](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L1801) | — | Singleton nativo. Comprobar isConfigured |
| [showInAppMessagesIfNeeded](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L860) | `showInAppMessages` |  |
| [showManageSubscriptions](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L884) | `showManageSubscriptions` |  |
| [spendVirtualCurrencies](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L797) | `spendVirtualCurrencies` |  |
| [spendVirtualCurrency](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L809) | `spendVirtualCurrencies` | Un único código en amounts |
| [store](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L284) | `getState` | store |
| [storefrontCountryCode](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L159) | `getStorefront` | countryCode |
| [storefrontLocale](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L168) | `getStorefrontLocale` |  |
| [syncAmazonPurchase](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L424) | `syncAmazonPurchase` |  |
| [syncAttributesAndOfferingsIfNeeded](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L488) | `syncAttributesAndOfferingsIfNeeded` |  |
| [syncObserverModeAmazonPurchase](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L390) | `syncAmazonPurchase` | Alias anterior |
| [syncPurchases](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L367) | `syncPurchases` |  |
| [track](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L910) | — | Eventos de interfaz emitidos por RevenueCatUI |
| [trackCustomPaywallImpression](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L924) | `trackCustomPaywallImpression` |  |
| [trackedEventListener](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L207) | `setTrackedEvents` |  |
| [updatedCustomerInfoListener](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt#L175) | `customerInfoUpdated` | Evento |

### PurchasesConfiguration.kt

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [adTrackingEnabled](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L190) | `configure` | Opción adTrackingEnabled |
| [appUserID](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L169) | `configure` | Opción appUserID |
| [automaticDeviceIdentifierCollectionEnabled](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L342) | `configure` | Opción deviceIdentifierCollectionMode |
| [build](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L386) | `configure` | Construcción interna |
| [dangerousSettings](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L317) | `configure` | Opción autoSyncPurchases |
| [deviceIdentifierCollectionMode](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L335) | `configure` | Opción deviceIdentifierCollectionMode |
| [diagnosticsEnabled](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L261) | `configure` | Opción diagnosticsEnabled |
| [entitlementVerificationMode](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L310) | `configure` | Opción verificationMode |
| [equals](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L392) | — | Comparación de objetos JVM |
| [galaxyBillingMode](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L370) | `configure` | Opción galaxyBillingMode |
| [hashCode](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L416) | — | Identidad de objetos JVM |
| [iamEnabled](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L379) | `configure` | Opción iamEnabled |
| [informationalVerificationModeAndDiagnosticsEnabled](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L287) | `configure` | Opción verificationMode + diagnosticsEnabled |
| [observerMode](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L207) | `configure` | Opción purchasesAreCompletedBy |
| [pendingTransactionsForPrepaidPlansEnabled](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L326) | `configure` | Opción pendingTransactionsForPrepaidPlansEnabled |
| [preferredUILocaleOverride](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L362) | `configure` | Opción preferredLocale |
| [purchasesAreCompletedBy](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L230) | `configure` | Opción purchasesAreCompletedBy |
| [service](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L238) | — | ExecutorService del host Android |
| [showInAppMessagesAutomatically](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L180) | `configure` | Opción shouldShowInAppMessagesAutomatically |
| [store](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt#L246) | `configure` | Opción store |

### PurchaseParams.kt

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [addOnPackages](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt#L180) | `purchaseProduct` | Opción addOnPackages |
| [addOnStoreProducts](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt#L199) | `purchaseProduct` | Opción addOnStoreProducts |
| [addOnSubscriptionOptions](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt#L217) | `purchaseProduct` | Opción addOnSubscriptionOptions |
| [build](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt#L249) | `purchaseProduct` | Construcción interna |
| [googleReplacementMode](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt#L150) | `purchaseProduct` | Opción googleReplacementMode |
| [isPersonalizedPrice](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt#L124) | `purchaseProduct` | Opción googleIsPersonalizedPrice |
| [oldProductId](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt#L139) | `purchaseProduct` | Opción googleOldProductId |
| [presentedOfferingContext](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt#L111) | `purchaseProduct` | Opción presentedOfferingContext |
| [replacementMode](https://github.com/RevenueCat/purchases-android/blob/11.10.0/purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt#L161) | `purchaseProduct` | Opción storeReplacementMode |

## purchases-ios 5.110.0

### PurchasesType.swift

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [allowSharingAppStoreAccount](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1170) | `setAllowSharingStoreAccount` | Compatibilidad |
| [appUserID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L36) | `getAppUserID` | También configure y logIn |
| [attribution](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1066) | `setAttributes` | Más setters en el inventario de Attribution |
| [beginRefundRequest](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L822) | `beginRefundRequestForProduct` | También beginRefundRequestForEntitlement |
| [beginRefundRequestForActiveEntitlement](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L861) | `beginRefundRequestForActiveEntitlement` |  |
| [cachedCustomerInfo](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L219) | `getCustomerInfo` | CACHE_ONLY |
| [cachedOfferings](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L261) | `getCachedOfferings` |  |
| [cachedVirtualCurrencies](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1148) | `getCachedVirtualCurrencies` |  |
| [checkTrialOrIntroDiscountEligibility](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L651) | `checkTrialOrIntroductoryPriceEligibility` |  |
| [collectDeviceIdentifiers](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1210) | `collectDeviceIdentifiers` |  |
| [customerInfo](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L200) | `getCustomerInfo` |  |
| [customerInfoStream](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1252) | `customerInfoUpdated` | Evento |
| [delegate](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L67) | `customerInfoUpdated` | También promotedPurchase y shouldShowPriceConsent |
| [eligiblePromotionalOffers](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L773) | `getEligiblePromotionalOffers` |  |
| [eligibleWinBackOffers](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L784) | `getEligibleWinBackOffers` |  |
| [finishTransactions](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1227) | `setPurchasesAreCompletedBy` | REVENUECAT o MY_APP |
| [getCustomerInfo](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L181) | `getCustomerInfo` |  |
| [getOfferings](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L238) | `getOfferings` |  |
| [getProducts](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L284) | `getProducts` |  |
| [getPromotionalOffer](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L745) | `getPromotionalOffer` |  |
| [getStorefront](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L81) | `getStorefront` |  |
| [getVirtualCurrencies](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1121) | `getVirtualCurrencies` |  |
| [invalidateCustomerInfoCache](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L455) | `invalidateCustomerInfoCache` |  |
| [invalidateVirtualCurrenciesCache](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1161) | `invalidateVirtualCurrenciesCache` |  |
| [isAnonymous](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L52) | `isAnonymous` |  |
| [logIn](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L118) | `logIn` |  |
| [logOut](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L159) | `logOut` |  |
| [offerings](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L252) | `getOfferings` |  |
| [presentCodeRedemptionSheet](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L879) | `presentCodeRedemptionSheet` |  |
| [presentMultiSeatInvitationSheet](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L964) | `presentMultiSeatInvitationSheet` |  |
| [products](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L304) | `getProducts` |  |
| [promotionalOffer](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L759) | `getPromotionalOffer` |  |
| [purchase](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L330) | `purchaseProduct` | También purchasePackage y purchaseSubscriptionOption en Android |
| [purchaseWithParams](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1213) | `purchasePackage` | También purchaseProduct |
| [purchasesAreCompletedBy](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L60) | `setPurchasesAreCompletedBy` | También configure y getState |
| [recordPurchase](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1381) | `recordPurchase` |  |
| [redeemWebPurchase](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1106) | `redeemWebPurchase` |  |
| [restorePurchases](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L474) | `restorePurchases` |  |
| [setAd](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1198) | `setAd` |  |
| [setAdGroup](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1196) | `setAdGroup` |  |
| [setAdjustID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1182) | `setAdjustID` |  |
| [setAppsflyerID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1184) | `setAppsflyerID` |  |
| [setAttributes](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1167) | `setAttributes` |  |
| [setCampaign](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1194) | `setCampaign` |  |
| [setCleverTapID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1204) | `setCleverTapID` |  |
| [setCreative](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1202) | `setCreative` |  |
| [setDisplayName](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1176) | `setDisplayName` |  |
| [setEmail](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1172) | `setEmail` |  |
| [setFBAnonymousID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1186) | `setFBAnonymousID` |  |
| [setFirebaseAppInstanceID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1208) | `setFirebaseAppInstanceID` |  |
| [setKeyword](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1200) | `setKeyword` |  |
| [setMediaSource](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1192) | `setMediaSource` |  |
| [setMixpanelDistinctID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1206) | `setMixpanelDistinctID` |  |
| [setMparticleID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1188) | `setMparticleID` |  |
| [setOnesignalID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1190) | `setOnesignalID` |  |
| [setPhoneNumber](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1174) | `setPhoneNumber` |  |
| [setPushToken](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1178) | `setPushToken` |  |
| [setPushTokenString](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1180) | `setPushToken` | Token en texto |
| [showManageSubscriptions](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L924) | `showManageSubscriptions` |  |
| [showPriceConsentIfNeeded](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L899) | `showPriceConsentIfNeeded` |  |
| [showStoreMessages](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1330) | `showInAppMessages` |  |
| [spendVirtualCurrencies](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1137) | `spendVirtualCurrencies` |  |
| [storeFrontCountryCode](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L47) | `getStorefront` | countryCode |
| [syncAttributesAndOfferingsIfNeeded](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1081) | `syncAttributesAndOfferingsIfNeeded` |  |
| [syncPurchases](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L509) | `syncPurchases` |  |
| [virtualCurrencies](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchasesType.swift#L1428) | `getVirtualCurrencies` |  |

### Purchases.swift

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [adRewards](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2174) | `getAdRewards` |  |
| [adTracker](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L311) | `setAdTrackingEnabled` | También trackAd… y trackRewardedAd… |
| [addAttributionData](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2899) | `setAttributes` | API anterior. Usar setters del proveedor |
| [allowSharingAppStoreAccount](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2879) | `setAllowSharingStoreAccount` | Compatibilidad |
| [apiKey](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3055) | — | Estado, caché o implementación interna de RevenueCat |
| [appUserID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1212) | `getAppUserID` | También configure y logIn |
| [attribution](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L260) | `setAttributes` | Más setters en el inventario de Attribution |
| [authentication](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1330) | `logInWithIdentity` | También getCurrentAccessToken y setAuthenticationListener |
| [beginRefundRequest](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1806) | `beginRefundRequestForProduct` | También beginRefundRequestForEntitlement |
| [beginRefundRequestForActiveEntitlement](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1824) | `beginRefundRequestForActiveEntitlement` |  |
| [cachePurchaseData](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2994) | — | Estado, caché o implementación interna de RevenueCat |
| [cachedCustomerInfo](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1589) | `getCustomerInfo` | CACHE_ONLY |
| [cachedOfferings](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1242) | `getCachedOfferings` |  |
| [cachedProductEntitlementMapping](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1585) | — | Estado, caché o implementación interna de RevenueCat |
| [cachedVirtualCurrencies](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1921) | `getCachedVirtualCurrencies` |  |
| [cachedWorkflow](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1274) | — | Interna del flujo nativo de checkpoints y paywalls |
| [canMakePayments](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L184) | `canMakePayments` |  |
| [checkTrialOrIntroDiscountEligibility](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1704) | `checkTrialOrIntroductoryPriceEligibility` |  |
| [clearCachedPurchaseData](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3009) | — | Estado, caché o implementación interna de RevenueCat |
| [configure](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2488) | `configure` |  |
| [configureInCustomEntitlementsComputationMode](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2702) | — | Requiere ENABLE_CUSTOM_ENTITLEMENT_COMPUTATION |
| [configuredStoreEnvironment](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L356) | — | Estado, caché o implementación interna de RevenueCat |
| [createTicket](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2111) | `presentCustomerCenter` | Interna de RevenueCatUI. Envío mediante la interfaz de soporte |
| [customerInfo](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1576) | `getCustomerInfo` |  |
| [customerInfoStream](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1595) | `customerInfoUpdated` | Evento |
| [debugLogsEnabled](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2865) | `setLogLevel` | DEBUG o INFO |
| [delegate](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L92) | `customerInfoUpdated` | También promotedPurchase y shouldShowPriceConsent |
| [eligiblePromotionalOffers](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1775) | `getEligiblePromotionalOffers` |  |
| [eligibleWinBackOffers](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3710) | `getEligibleWinBackOffers` |  |
| [eventsListener](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L122) | `setTrackedEvents` |  |
| [failedToLoadFontWithConfig](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2126) | — | Estado, caché o implementación interna de RevenueCat |
| [finishTransactions](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2888) | `setPurchasesAreCompletedBy` | REVENUECAT o MY_APP |
| [forceUniversalAppStore](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L163) | — | Migración de aplicaciones macOS |
| [frameworkVersion](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L258) | `getState` | frameworkVersion |
| [generateRewardVerificationToken](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2192) | `generateRewardVerificationToken` |  |
| [getCustomerInfo](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1561) | `getCustomerInfo` |  |
| [getOfferings](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1218) | `getOfferings` |  |
| [getOrCreateCheckpointsManager](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L129) | — | Interna del flujo nativo de checkpoints y paywalls |
| [getProducts](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1600) | `getProducts` |  |
| [getPromotionalOffer](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1761) | `getPromotionalOffer` |  |
| [getStorefront](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1435) | `getStorefront` |  |
| [getVirtualCurrencies](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1903) | `getVirtualCurrencies` |  |
| [installationMethod](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3084) | — | Estado, caché o implementación interna de RevenueCat |
| [invalidateCustomerInfoCache](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1687) | `invalidateCustomerInfoCache` |  |
| [invalidateVirtualCurrenciesCache](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1934) | `invalidateVirtualCurrenciesCache` |  |
| [isAnonymous](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1214) | `isAnonymous` |  |
| [isConfigured](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L83) | `isConfigured` |  |
| [isPurchaseAllowedByRestoreBehavior](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1508) | — | Requiere ENABLE_CUSTOM_ENTITLEMENT_COMPUTATION |
| [isSandbox](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1216) | `isSandbox` |  |
| [isUIPreviewMode](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3065) | — | Estado, caché o implementación interna de RevenueCat |
| [lastStandardCheckpointBackgroundDate](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1307) | — | Interna del flujo nativo de checkpoints y paywalls |
| [loadCustomerCenter](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2041) | `presentCustomerCenter` | Carga interna de la UI |
| [logHandler](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L198) | `setLogHandler` |  |
| [logIn](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1337) | `logIn` |  |
| [logLevel](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L144) | `setLogLevel` | Consultar con getState |
| [logOut](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1367) | `logOut` |  |
| [offerings](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1238) | `getOfferings` |  |
| [overridePreferredUILocale](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2437) | `overridePreferredLocale` |  |
| [parseAsWebPurchaseRedemption](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1208) | `isWebPurchaseRedemptionURL` | Usar la URL original en redeemWebPurchase |
| [pollHostedCheckout](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2082) | — | Interna de RevenueCatUI. Gestionada durante la presentación o el pago |
| [pollRewardVerification](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2228) | `pollRewardVerification` |  |
| [preferredLocaleOverride](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3072) | `overridePreferredLocale` |  |
| [preferredLocales](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3060) | — | Estado, caché o implementación interna de RevenueCat |
| [prepareExternalPurchaseLink](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2143) | — | Interna de RevenueCatUI. Gestionada durante la presentación o el pago |
| [presentCodeRedemptionSheet](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1752) | `presentCodeRedemptionSheet` |  |
| [presentMultiSeatInvitationSheet](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3196) | `presentMultiSeatInvitationSheet` |  |
| [products](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1604) | `getProducts` |  |
| [promotionalOffer](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1770) | `getPromotionalOffer` |  |
| [proxyURL](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L153) | `setProxyURL` | Consultar con getProxyURL |
| [purchase](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1609) | `purchaseProduct` | También purchasePackage y purchaseSubscriptionOption en Android |
| [purchasesAreCompletedBy](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L262) | `setPurchasesAreCompletedBy` | También configure y getState |
| [recordPurchase](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1843) | `recordPurchase` |  |
| [redeemWebPurchase](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1886) | `redeemWebPurchase` |  |
| [remoteConfigEnabled](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3079) | — | Estado, caché o implementación interna de RevenueCat |
| [resolveBranch](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1279) | — | Interna del flujo nativo de checkpoints y paywalls |
| [resolveCheckpoint](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1293) | — | Interna del flujo nativo de checkpoints y paywalls |
| [restorePurchases](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1636) | `restorePurchases` |  |
| [shared](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L71) | — | Singleton nativo. Comprobar isConfigured |
| [showManageSubscriptions](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1784) | `showManageSubscriptions` |  |
| [showPriceConsentIfNeeded](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1740) | `showPriceConsentIfNeeded` |  |
| [showStoreMessages](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1836) | `showInAppMessages` |  |
| [simulatesAskToBuyInSandbox](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L175) | `setSimulatesAskToBuyInSandbox` |  |
| [spendVirtualCurrencies](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1956) | `spendVirtualCurrencies` |  |
| [spendVirtualCurrency](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1976) | `spendVirtualCurrencies` | Un único código en amounts |
| [startHostedCheckout](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2061) | — | Interna de RevenueCatUI. Gestionada durante la presentación o el pago |
| [storeFrontCountryCode](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L267) | `getStorefront` | countryCode |
| [storeFrontLocale](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L272) | `getStorefrontLocale` |  |
| [subscriptionHistoryTracker](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L354) | — | Estado, caché o implementación interna de RevenueCat |
| [switchUser](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1495) | — | Requiere ENABLE_CUSTOM_ENTITLEMENT_COMPUTATION |
| [syncAttributesAndOfferingsIfNeeded](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1375) | `syncAttributesAndOfferingsIfNeeded` |  |
| [syncPurchases](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1691) | `syncPurchases` |  |
| [track](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2021) | — | Eventos de interfaz emitidos por RevenueCatUI |
| [trackCustomPaywallImpression](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L3139) | `trackCustomPaywallImpression` |  |
| [useExternalPurchaseCustomLinks](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L2150) | `configure` | useExternalPurchaseCustomLinks |
| [verboseLogHandler](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L224) | — | El evento log utiliza el handler estándar |
| [verboseLogs](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L252) | `setVerboseLogs` |  |
| [virtualCurrencies](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1925) | `getVirtualCurrencies` |  |
| [workflow](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1247) | — | Interna del flujo nativo de checkpoints y paywalls |
| [workflowPreview](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Purchases.swift#L1252) | — | Interna del flujo nativo de checkpoints y paywalls |

### Attribution.swift

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [attributesForCurrentUser](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L131) | `getAttributesForCurrentUser` |  |
| [collectDeviceIdentifiers](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L147) | `collectDeviceIdentifiers` |  |
| [enableAdServicesAttributionTokenCollection](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L67) | `enableAdServicesAttributionTokenCollection` |  |
| [setAd](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L522) | `setAd` |  |
| [setAdGroup](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L510) | `setAdGroup` |  |
| [setAdjustID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L240) | `setAdjustID` |  |
| [setAirbridgeDeviceID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L344) | `setAirbridgeDeviceID` |  |
| [setAirshipChannelID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L318) | `setAirshipChannelID` |  |
| [setAmplitudeDeviceID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L474) | `setAmplitudeDeviceID` |  |
| [setAmplitudeUserID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L461) | `setAmplitudeUserID` |  |
| [setAppsFlyerConversionData](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L572) | `setAppsFlyerConversionData` |  |
| [setAppsflyerID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L253) | `setAppsflyerID` |  |
| [setAppstackAttributionParams](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L592) | `setAppstackAttributionParams` |  |
| [setAttributes](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L161) | `setAttributes` |  |
| [setCampaign](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L498) | `setCampaign` |  |
| [setCleverTapID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L331) | `setCleverTapID` |  |
| [setCreative](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L546) | `setCreative` |  |
| [setDisplayName](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L197) | `setDisplayName` |  |
| [setEmail](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L173) | `setEmail` |  |
| [setFBAnonymousID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L266) | `setFBAnonymousID` |  |
| [setFirebaseAppInstanceID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L427) | `setFirebaseAppInstanceID` |  |
| [setKeyword](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L534) | `setKeyword` |  |
| [setKochavaDeviceID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L357) | `setKochavaDeviceID` |  |
| [setMediaSource](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L486) | `setMediaSource` |  |
| [setMixpanelDistinctID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L414) | `setMixpanelDistinctID` |  |
| [setMparticleID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L279) | `setMparticleID` |  |
| [setOnesignalID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L292) | `setOnesignalID` |  |
| [setOnesignalUserID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L305) | `setOnesignalUserID` |  |
| [setPhoneNumber](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L185) | `setPhoneNumber` |  |
| [setPostHogUserID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L448) | `setPostHogUserID` |  |
| [setPushToken](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L212) | `setPushToken` |  |
| [setPushTokenString](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L227) | `setPushToken` | Token en texto |
| [setSingularDeviceID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L401) | `setSingularDeviceID` |  |
| [setSolarEngineAccountId](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L377) | `setSolarEngineAccountID` |  |
| [setSolarEngineDistinctId](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L367) | `setSolarEngineDistinctID` |  |
| [setSolarEngineVisitorId](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L387) | `setSolarEngineVisitorID` |  |
| [setTenjinAnalyticsInstallationID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/Attribution.swift#L437) | `setTenjinAnalyticsInstallationID` |  |

### PurchaseParams.swift

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [confirmInScene](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L189) | `purchaseProduct` | Escena de la ventana del motor cuando está disponible |
| [confirmInWindow](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L211) | — | Ventana AppKit de macOS |
| [introductoryOfferEligibilityJWS](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L245) | `purchaseProduct` | Opción introductoryOfferEligibilityJWS |
| [metadata](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L167) | — | Requiere ENABLE_TRANSACTION_METADATA |
| [presentationContext](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L144) | — | Interna de RevenueCatUI. Gestionada durante la presentación o el pago |
| [promotionalOffer](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L138) | `purchaseProduct` | Opción signedDiscountHandle |
| [promotionalOfferOptions](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L306) | — | Requiere ENABLE_CUSTOM_ENTITLEMENT_COMPUTATION |
| [quantity](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L155) | `purchaseProduct` | Opción quantity |
| [seats](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L264) | `purchaseProduct` | Opción seats |
| [suppressStoreMultiSeatInvitationSheet](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L286) | `purchaseProduct` | Opción suppressStoreMultiSeatInvitationSheet |
| [winBackOffer](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Purchases/PurchaseParams.swift#L227) | `purchaseProduct` | Opción winBackOfferID |

### Configuration.swift

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [adTrackingEnabled](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L497) | `configure` | Opción adTrackingEnabled |
| [apiKey](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L209) | — | Estado, caché o implementación interna de RevenueCat |
| [appUserID](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L226) | `configure` | Opción appUserID |
| [automaticDeviceIdentifierCollectionEnabled](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L398) | `configure` | Opción deviceIdentifierCollectionMode |
| [dangerousSettings](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L271) | `configure` | Opción autoSyncPurchases |
| [deviceIdentifierCollectionMode](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L387) | `configure` | Opción deviceIdentifierCollectionMode |
| [diagnosticsEnabled](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L350) | `configure` | Opción diagnosticsEnabled |
| [entitlementVerificationMode](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L334) | `configure` | Opción verificationMode |
| [iamEnabled](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L409) | `configure` | Opción iamEnabled |
| [introEligibilityWarmupPriority](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L381) | `configure` | Opción introEligibilityWarmupPriority |
| [networkTimeout](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L277) | `configure` | Opción networkTimeout |
| [platformInfo](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L289) | `configure` | Identificación del puente |
| [preferredUILocaleOverride](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L476) | `configure` | Opción preferredLocale |
| [purchasesAreCompletedBy](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L249) | `configure` | Opción purchasesAreCompletedBy |
| [showStoreMessagesAutomatically](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L308) | `configure` | Opción shouldShowInAppMessagesAutomatically |
| [storeKit1Timeout](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L283) | `configure` | Opción storeKit1Timeout |
| [storeKitVersion](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L367) | `configure` | Opción storeKitVersion |
| [useExternalPurchaseCustomLinks](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L445) | `configure` | Opción useExternalPurchaseCustomLinks |
| [userDefaults](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Purchasing/Configuration.swift#L262) | `configure` | Opción userDefaultsSuiteName |

### PurchasesDiagnostics.swift

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [checkSDKHealth](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Support/PurchasesDiagnostics.swift#L237) | `checkSDKHealth` |  |
| [healthReport](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Support/PurchasesDiagnostics.swift#L248) | `getSDKHealthReport` | Solo iOS con DEBUG de Swift y de Clang |
| [testSDKHealth](https://github.com/RevenueCat/purchases-ios/blob/5.110.0/Sources/Support/PurchasesDiagnostics.swift#L217) | `checkSDKHealth` | Obsoleto. Compatibilidad con dependencias sin checkSDKHealth |

## purchases-unity 11.4.0

### PaywallsPresenter.cs

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [Present](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallsPresenter.cs#L21) | `presentPaywall` |  |
| [PresentIfNeeded](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallsPresenter.cs#L43) | `presentPaywallIfNeeded` |  |

### PaywallsBehaviour.cs

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [OnCancelled](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallsBehaviour.cs#L40) | `paywallDismissed` | Resultado CANCELLED |
| [OnError](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallsBehaviour.cs#L46) | `paywallDismissed` | Resultado ERROR |
| [OnNotPresented](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallsBehaviour.cs#L43) | `paywallDismissed` | Resultado NOT_PRESENTED |
| [OnPurchased](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallsBehaviour.cs#L34) | `paywallDismissed` | Resultado PURCHASED |
| [OnRestored](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallsBehaviour.cs#L37) | `paywallDismissed` | Resultado RESTORED |
| [PresentPaywall](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallsBehaviour.cs#L87) | `presentPaywall` |  |

### PaywallListener.cs

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [OnInteraction](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L75) | `paywallInteraction` | Evento |
| [OnPurchaseCancelled](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L39) | `paywallPurchaseCancelled` | Evento |
| [OnPurchaseCompleted](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L29) | `paywallPurchaseCompleted` | Evento |
| [OnPurchaseError](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L34) | `paywallPurchaseError` | Evento |
| [OnPurchaseStarted](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L24) | `paywallPurchaseStarted` | Evento |
| [OnRestoreCompleted](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L49) | `paywallRestoreCompleted` | Evento |
| [OnRestoreError](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L54) | `paywallRestoreError` | Evento |
| [OnRestoreStarted](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L44) | `paywallRestoreStarted` | Evento |
| [OnUrlOpened](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L66) | `paywallURLOpened` | Evento |
| [OnWebCheckoutOpened](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PaywallListener.cs#L60) | `paywallWebCheckoutOpened` | Evento |

### PurchaseLogic.cs

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [PerformPurchase](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PurchaseLogic.cs#L30) | `resolvePaywallRequest` | Vista incrustada con customPurchaseLogic |
| [PerformRestore](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/PurchaseLogic.cs#L35) | `resolvePaywallRequest` | Vista incrustada con customPurchaseLogic |

### CustomerCenterPresenter.cs

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [Present](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterPresenter.cs#L33) | `presentCustomerCenter` |  |

### CustomerCenterCallbacks.cs

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [OnCustomActionSelected](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L169) | `customerCenterCustomAction` | Evento |
| [OnFeedbackSurveyCompleted](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L125) | `customerCenterFeedback` | Evento |
| [OnManagementOptionSelected](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L164) | `customerCenterManagementOption` | Evento |
| [OnPromotionalOfferSucceeded](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L174) | `customerCenterPromotionalOffer` | Evento |
| [OnRefundRequestCompleted](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L157) | `customerCenterRefundCompleted` | Evento |
| [OnRefundRequestStarted](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L151) | `customerCenterRefundStarted` | Evento |
| [OnRestoreCompleted](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L135) | `customerCenterRestoreCompleted` | Evento |
| [OnRestoreFailed](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L140) | `customerCenterRestoreError` | Evento |
| [OnRestoreStarted](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L145) | `customerCenterRestoreStarted` | Evento |
| [OnShowingManageSubscriptions](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/CustomerCenterCallbacks.cs#L130) | `customerCenterManageSubscriptions` | Evento |

### Checkpoints.cs

| API | Entrada Lua | Alcance |
| --- | --- | --- |
| [Checkpoint](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/Checkpoints.cs#L49) | `presentCheckpoint` | Use useCustomPaywallPresenter para el presentador del juego |
| [SetPaywallPresenter](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCatUI/Scripts/Checkpoints.cs#L78) | `presentCheckpoint` | Use useCustomPaywallPresenter para el presentador del juego |
