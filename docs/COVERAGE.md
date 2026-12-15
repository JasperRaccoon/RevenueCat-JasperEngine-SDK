# Cobertura por operación

Generada con `python3 tools/check.py --write`. Consulta las [pruebas](TESTING.md), [limitaciones](LIMITS.md) y el [inventario de SDK nativos y UI de Unity](NATIVE.md).

124 operaciones asíncronas. Hay 101 comunes, 4 exclusivas de Android y 19 exclusivas de iOS. Cada enlace a código identifica una rama nativa. Los enlaces de prueba señalan una llamada y su resultado esperado en el host aislado. Un guion en una columna de prueba indica que no hay caso directo. Los casos «sin soporte» verifican un rechazo según la plataforma, versión u opción. La prueba de cancelación verifica el evento global al retirar el receptor del callback. Se aplican los requisitos de dispositivo, tienda y cuenta.

## Operaciones incluidas en las pruebas nativas

Cada operación de la plataforma se cuenta una vez. Un éxito significa que el puente completó la llamada sin error en la aplicación aislada. Puede ser una respuesta vacía, un booleano falso o el envío de un evento con el seguimiento desactivado. Los casos con rechazo esperado se cuentan aparte si no hay caso de éxito. Consulta [los resultados y su alcance](TESTING.md#resultados-de-la-verificación).

| Plataforma | Implementadas | Con caso de éxito | Solo rechazo | Sin caso directo |
| --- | --- | --- | --- | --- |
| Android | 105 | 97 | 6 | 2 |
| iOS | 120 | 102 | 8 | 10 |

## Referencia por operación

Juego enlaza la primera llamada explícita de la escena Lua exportada. StoreKit enlaza la [prueba local de Apple](TESTING.md#storekit-local-con-xctest). Ambas columnas incluyen ejercicios de error y de éxito y se mantienen al margen del recuento de los casos JSON.

| Operación Lua | Android | iOS | Prueba Android | Prueba iOS | Juego | StoreKit |
| --- | --- | --- | --- | --- | --- | --- |
| `beginRefundRequestForActiveEntitlement` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L529) | — | — | — | — |
| `beginRefundRequestForEntitlement` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L527) | — | — | — | — |
| `beginRefundRequestForProduct` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L525) | — | — | — | — |
| `canMakePayments` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L299) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L393) | [éxito](../tests/fixtures/cases.json#L163) | [éxito](../tests/fixtures/cases.json#L163) | [Lua](../tests/game/Smoke.lua#L147) | — |
| `checkSDKHealth` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L425) | — | [Release](../tests/fixtures/ios-release.json#L3) [error](../tests/fixtures/ios.json#L33) [éxito](../tests/fixtures/ios.json#L27) | [Lua](../tests/game/Smoke.lua#L229) | — |
| `checkTrialOrIntroductoryPriceEligibility` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L343) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L480) | [éxito](../tests/fixtures/cases.json#L31) | [éxito](../tests/fixtures/cases.json#L31) | — | — |
| `collectDeviceIdentifiers` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L387) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L544) | — | — | — | — |
| `completeCheckpointPaywall` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L365) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L498) | [error](../tests/fixtures/cases.json#L75) | [error](../tests/fixtures/cases.json#L75) | [Lua](../tests/game/Smoke.lua#L92) | — |
| `completePromotedPurchase` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L532) | — | [error](../tests/fixtures/ios.json#L17) | — | — |
| `configure` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L275) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L366) | [Release](../tests/fixtures/release.json#L2) [error](../tests/fixtures/cases.json#L5) [éxito](../tests/fixtures/cases.json#L12) | [Release](../tests/fixtures/release.json#L2) [error](../tests/fixtures/cases.json#L5) [éxito](../tests/fixtures/cases.json#L12) | [Lua](../tests/game/Smoke.lua#L141) | [XCTest](../tests/ios/StoreKitTests.m#L62) |
| `detachCheckpoint` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L365) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L498) | [éxito](../tests/fixtures/cases.json#L77) | [éxito](../tests/fixtures/cases.json#L77) | [Lua](../tests/game/Smoke.lua#L89) | — |
| `dismissView` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L361) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L494) | [éxito](../tests/fixtures/cases.json#L129) | [éxito](../tests/fixtures/cases.json#L129) | [Lua](../tests/game/Smoke.lua#L220) | — |
| `enableAdServicesAttributionTokenCollection` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L531) | — | — | — | — |
| `generateRewardVerificationToken` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L431) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L586) | [éxito](../tests/fixtures/cases.json#L180) | [éxito](../tests/fixtures/cases.json#L180) | [Lua](../tests/game/Smoke.lua#L204) | — |
| `getAdRewards` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L430) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L585) | [éxito](../tests/fixtures/cases.json#L178) | [éxito](../tests/fixtures/cases.json#L178) | [Lua](../tests/game/Smoke.lua#L73) | — |
| `getAmazonLWAConsentStatus` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L375) | — | [éxito](../tests/fixtures/android.json#L15) | — | — | — |
| `getAppUserID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L314) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L424) | [éxito](../tests/fixtures/cases.json#L17) | [éxito](../tests/fixtures/cases.json#L17) | [Lua](../tests/game/Smoke.lua#L225) | — |
| `getAttributesForCurrentUser` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L386) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L543) | [éxito](../tests/fixtures/cases.json#L118) | [éxito](../tests/fixtures/cases.json#L118) | — | — |
| `getCachedOfferings` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L464) | [sin soporte](../tests/fixtures/android.json#L4) | [éxito](../tests/fixtures/ios.json#L3) | — | — |
| `getCachedVirtualCurrencies` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L369) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L503) | [éxito](../tests/fixtures/cases.json#L67) | [éxito](../tests/fixtures/cases.json#L67) | — | — |
| `getCurrentAccessToken` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L319) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L447) | [éxito](../tests/fixtures/cases.json#L120) | [éxito](../tests/fixtures/cases.json#L120) | — | — |
| `getCurrentOfferingForPlacement` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L332) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L469) | [éxito](../tests/fixtures/cases.json#L25) | [éxito](../tests/fixtures/cases.json#L25) | [Lua](../tests/game/Smoke.lua#L152) | [XCTest](../tests/ios/StoreKitTests.m#L68) |
| `getCustomerInfo` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L324) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L453) | [error](../tests/fixtures/cases.json#L70) [éxito](../tests/fixtures/cases.json#L20) | [error](../tests/fixtures/cases.json#L70) [éxito](../tests/fixtures/cases.json#L20) | [Lua](../tests/game/Smoke.lua#L150) | [XCTest](../tests/ios/StoreKitTests.m#L97) |
| `getEligiblePromotionalOffers` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L511) | — | [éxito](../tests/fixtures/ios.json#L22) | — | — |
| `getEligibleWinBackOffers` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L511) | — | [éxito](../tests/fixtures/ios.json#L24) | — | — |
| `getMultiSeatInfo` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L512) | — | [sin soporte](../tests/fixtures/ios.json#L9) | — | — |
| `getOfferings` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L331) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L463) | [éxito](../tests/fixtures/cases.json#L24) | [éxito](../tests/fixtures/cases.json#L24) | — | — |
| `getProducts` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L334) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L472) | [éxito](../tests/fixtures/cases.json#L29) | [éxito](../tests/fixtures/cases.json#L29) | [Lua](../tests/game/Smoke.lua#L164) | [XCTest](../tests/ios/StoreKitTests.m#L66) |
| `getPromotionalOffer` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L511) | [sin soporte](../tests/fixtures/android.json#L10) | [error](../tests/fixtures/ios.json#L12) | — | — |
| `getProxyURL` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L277) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L368) | [éxito](../tests/fixtures/cases.json#L8) | [éxito](../tests/fixtures/cases.json#L8) | — | — |
| `getSDKHealthReport` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L435) | — | [Release](../tests/fixtures/ios-release.json#L4) [éxito](../tests/fixtures/ios.json#L28) | [Lua](../tests/game/Smoke.lua#L231) | — |
| `getState` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L276) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L367) | [Release](../tests/fixtures/release.json#L3) [éxito](../tests/fixtures/cases.json#L2) | [Release](../tests/fixtures/release.json#L3) [éxito](../tests/fixtures/cases.json#L2) | [Lua](../tests/game/Smoke.lua#L146) | — |
| `getStorefront` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L338) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L476) | [éxito](../tests/fixtures/android.json#L11) | [éxito](../tests/fixtures/ios.json#L20) | — | — |
| `getStorefrontLocale` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L339) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L477) | [éxito](../tests/fixtures/android.json#L12) | [éxito](../tests/fixtures/ios.json#L21) | — | — |
| `getVirtualCurrencies` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L368) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L502) | [éxito](../tests/fixtures/cases.json#L66) | [éxito](../tests/fixtures/cases.json#L66) | [Lua](../tests/game/Smoke.lua#L200) | — |
| `invalidateCustomerInfoCache` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L330) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L462) | [éxito](../tests/fixtures/cases.json#L64) | [éxito](../tests/fixtures/cases.json#L64) | — | — |
| `invalidateVirtualCurrenciesCache` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L370) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L504) | [éxito](../tests/fixtures/cases.json#L68) | [éxito](../tests/fixtures/cases.json#L68) | — | — |
| `isAnonymous` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L315) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L442) | [éxito](../tests/fixtures/cases.json#L18) | [éxito](../tests/fixtures/cases.json#L18) | [Lua](../tests/game/Smoke.lua#L227) | — |
| `isSandbox` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L443) | — | [éxito](../tests/fixtures/ios.json#L7) | — | — |
| `isWebPurchaseRedemptionURL` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L366) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L500) | [éxito](../tests/fixtures/cases.json#L19) | [éxito](../tests/fixtures/cases.json#L19) | [Lua](../tests/game/Smoke.lua#L210) | — |
| `logIn` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L316) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L444) | [error](../tests/fixtures/cases.json#L127) [éxito](../tests/fixtures/cases.json#L159) | [error](../tests/fixtures/cases.json#L127) [éxito](../tests/fixtures/cases.json#L159) | [Lua](../tests/game/Smoke.lua#L224) | — |
| `logInWithIdentity` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L318) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L446) | [error](../tests/fixtures/android.json#L14) | [error](../tests/fixtures/ios.json#L19) | — | — |
| `logOut` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L317) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L445) | [éxito](../tests/fixtures/cases.json#L161) | [éxito](../tests/fixtures/cases.json#L161) | [Lua](../tests/game/Smoke.lua#L125) | — |
| `overridePreferredLocale` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L372) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L508) | [éxito](../tests/fixtures/cases.json#L79) | [éxito](../tests/fixtures/cases.json#L79) | — | — |
| `pollRewardVerification` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L432) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L588) | [éxito](../tests/fixtures/cases.json#L181) | [éxito](../tests/fixtures/cases.json#L181) | [Lua](../tests/game/Smoke.lua#L206) | — |
| `presentCheckpoint` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L364) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L497) | [error](../tests/fixtures/cases.json#L72) [éxito](../tests/fixtures/cases.json#L74) | [error](../tests/fixtures/cases.json#L72) [éxito](../tests/fixtures/cases.json#L74) | [Lua](../tests/game/Smoke.lua#L76) | — |
| `presentCodeRedemptionSheet` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L523) | — | — | — | — |
| `presentCustomerCenter` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L364) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L497) | [éxito](../tests/fixtures/cases.json#L63) | [éxito](../tests/fixtures/cases.json#L63) | — | — |
| `presentMultiSeatInvitationSheet` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L512) | — | [sin soporte](../tests/fixtures/ios.json#L10) | — | — |
| `presentPaywall` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L364) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L497) | [error](../tests/fixtures/cases.json#L135) [éxito](../tests/fixtures/cases.json#L58) | [error](../tests/fixtures/cases.json#L135) [éxito](../tests/fixtures/cases.json#L58) | — | — |
| `presentPaywallIfNeeded` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L364) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L497) | [éxito](../tests/fixtures/cases.json#L40) | [éxito](../tests/fixtures/cases.json#L40) | [Lua](../tests/game/Smoke.lua#L214) | — |
| `presentPaywallPreview` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L358) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L520) | [éxito](../tests/fixtures/cases.json#L185) | [éxito](../tests/fixtures/cases.json#L185) | — | — |
| `purchasePackage` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L335) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L473) | [error](../tests/fixtures/cases.json#L3) [evento tras cancelación](../tests/fixtures/cases.json#L56) [sin soporte](../tests/fixtures/cases.json#L36) [éxito](../tests/fixtures/cases.json#L41) | [error](../tests/fixtures/cases.json#L3) [evento tras cancelación](../tests/fixtures/cases.json#L56) [sin soporte](../tests/fixtures/cases.json#L36) [éxito](../tests/fixtures/cases.json#L41) | [Lua](../tests/game/Smoke.lua#L161) | [XCTest](../tests/ios/StoreKitTests.m#L74) |
| `purchaseProduct` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L335) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L473) | [error](../tests/fixtures/cases.json#L45) [sin soporte](../tests/fixtures/android.json#L5) [éxito](../tests/fixtures/cases.json#L47) | [error](../tests/fixtures/cases.json#L45) [sin soporte](../tests/fixtures/ios.json#L11) [éxito](../tests/fixtures/cases.json#L47) | — | [XCTest](../tests/ios/StoreKitTests.m#L77) |
| `purchaseSubscriptionOption` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L335) | — | [error](../tests/fixtures/android.json#L8) | [sin soporte](../tests/fixtures/ios.json#L16) | — | — |
| `recordPurchase` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L530) | — | — | — | — |
| `redeemWebPurchase` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L367) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L501) | [error](../tests/fixtures/cases.json#L186) [éxito](../tests/fixtures/cases.json#L188) | [error](../tests/fixtures/cases.json#L186) [éxito](../tests/fixtures/cases.json#L188) | [Lua](../tests/game/Smoke.lua#L211) | — |
| `resolveCheckpointError` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L365) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L498) | [error](../tests/fixtures/cases.json#L76) | [error](../tests/fixtures/cases.json#L76) | [Lua](../tests/game/Smoke.lua#L98) | — |
| `resolvePaywallApproval` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L362) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L495) | [error](../tests/fixtures/cases.json#L152) [éxito](../tests/fixtures/cases.json#L145) | [error](../tests/fixtures/cases.json#L152) [éxito](../tests/fixtures/cases.json#L145) | — | — |
| `resolvePaywallRequest` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L361) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L494) | [error](../tests/fixtures/cases.json#L139) [éxito](../tests/fixtures/cases.json#L137) | [error](../tests/fixtures/cases.json#L139) [éxito](../tests/fixtures/cases.json#L137) | — | — |
| `restorePurchases` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L336) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L474) | [error](../tests/fixtures/cases.json#L4) [éxito](../tests/fixtures/cases.json#L38) | [error](../tests/fixtures/cases.json#L4) [éxito](../tests/fixtures/cases.json#L38) | [Lua](../tests/game/Smoke.lua#L223) | [XCTest](../tests/ios/StoreKitTests.m#L105) |
| `setAd` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L410) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L572) | [éxito](../tests/fixtures/cases.json#L110) | [éxito](../tests/fixtures/cases.json#L110) | — | — |
| `setAdGroup` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L409) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L571) | [éxito](../tests/fixtures/cases.json#L109) | [éxito](../tests/fixtures/cases.json#L109) | — | — |
| `setAdTrackingEnabled` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L351) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L515) | [éxito](../tests/fixtures/cases.json#L82) | [éxito](../tests/fixtures/cases.json#L82) | — | — |
| `setAdjustID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L392) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L549) | [éxito](../tests/fixtures/cases.json#L92) | [éxito](../tests/fixtures/cases.json#L92) | — | — |
| `setAirbridgeDeviceID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L405) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L562) | [éxito](../tests/fixtures/cases.json#L105) | [éxito](../tests/fixtures/cases.json#L105) | — | — |
| `setAirshipChannelID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L403) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L560) | [éxito](../tests/fixtures/cases.json#L103) | [éxito](../tests/fixtures/cases.json#L103) | — | — |
| `setAllowSharingStoreAccount` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L374) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L510) | [éxito](../tests/fixtures/cases.json#L184) | [éxito](../tests/fixtures/cases.json#L184) | — | — |
| `setAmplitudeDeviceID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L417) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L568) | [éxito](../tests/fixtures/cases.json#L114) | [éxito](../tests/fixtures/cases.json#L114) | — | — |
| `setAmplitudeUserID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L416) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L567) | [éxito](../tests/fixtures/cases.json#L113) | [éxito](../tests/fixtures/cases.json#L113) | — | — |
| `setAppsFlyerConversionData` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L418) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L575) | [éxito](../tests/fixtures/cases.json#L165) | [éxito](../tests/fixtures/cases.json#L165) | — | — |
| `setAppsflyerID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L393) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L550) | [éxito](../tests/fixtures/cases.json#L93) | [éxito](../tests/fixtures/cases.json#L93) | — | — |
| `setAppstackAttributionParams` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L419) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L576) | [éxito](../tests/fixtures/cases.json#L166) | [éxito](../tests/fixtures/cases.json#L166) | — | — |
| `setAttributes` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L382) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L538) | [éxito](../tests/fixtures/cases.json#L86) | [éxito](../tests/fixtures/cases.json#L86) | [Lua](../tests/game/Smoke.lua#L148) | — |
| `setAuthenticationListener` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L320) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L448) | [éxito](../tests/fixtures/cases.json#L78) | [éxito](../tests/fixtures/cases.json#L78) | — | — |
| `setCampaign` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L408) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L570) | [éxito](../tests/fixtures/cases.json#L108) | [éxito](../tests/fixtures/cases.json#L108) | — | — |
| `setCleverTapID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L396) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L553) | [éxito](../tests/fixtures/cases.json#L96) | [éxito](../tests/fixtures/cases.json#L96) | — | — |
| `setCreative` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L412) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L574) | [éxito](../tests/fixtures/cases.json#L112) | [éxito](../tests/fixtures/cases.json#L112) | — | — |
| `setDebugEvents` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L355) | — | [éxito](../tests/fixtures/android.json#L2) | — | — | — |
| `setDisplayName` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L390) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L547) | [éxito](../tests/fixtures/cases.json#L90) | [éxito](../tests/fixtures/cases.json#L90) | — | — |
| `setEmail` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L388) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L545) | [éxito](../tests/fixtures/cases.json#L88) | [éxito](../tests/fixtures/cases.json#L88) | — | — |
| `setFBAnonymousID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L394) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L551) | [éxito](../tests/fixtures/cases.json#L94) | [éxito](../tests/fixtures/cases.json#L94) | — | — |
| `setFirebaseAppInstanceID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L399) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L556) | [éxito](../tests/fixtures/cases.json#L99) | [éxito](../tests/fixtures/cases.json#L99) | — | — |
| `setKeyword` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L411) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L573) | [éxito](../tests/fixtures/cases.json#L111) | [éxito](../tests/fixtures/cases.json#L111) | — | — |
| `setKochavaDeviceID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L397) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L554) | [éxito](../tests/fixtures/cases.json#L97) | [éxito](../tests/fixtures/cases.json#L97) | — | — |
| `setLogHandler` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L289) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L384) | [éxito](../tests/fixtures/cases.json#L7) | [éxito](../tests/fixtures/cases.json#L7) | — | — |
| `setLogLevel` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L285) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L378) | [éxito](../tests/fixtures/cases.json#L6) | [éxito](../tests/fixtures/cases.json#L6) | — | — |
| `setMediaSource` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L407) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L569) | [éxito](../tests/fixtures/cases.json#L107) | [éxito](../tests/fixtures/cases.json#L107) | — | — |
| `setMixpanelDistinctID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L398) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L555) | [éxito](../tests/fixtures/cases.json#L98) | [éxito](../tests/fixtures/cases.json#L98) | — | — |
| `setMparticleID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L395) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L552) | [éxito](../tests/fixtures/cases.json#L95) | [éxito](../tests/fixtures/cases.json#L95) | — | — |
| `setOnesignalID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L401) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L558) | [éxito](../tests/fixtures/cases.json#L101) | [éxito](../tests/fixtures/cases.json#L101) | — | — |
| `setOnesignalUserID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L402) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L559) | [éxito](../tests/fixtures/cases.json#L102) | [éxito](../tests/fixtures/cases.json#L102) | — | — |
| `setPhoneNumber` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L389) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L546) | [éxito](../tests/fixtures/cases.json#L89) | [éxito](../tests/fixtures/cases.json#L89) | — | — |
| `setPostHogUserID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L404) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L561) | [éxito](../tests/fixtures/cases.json#L104) | [éxito](../tests/fixtures/cases.json#L104) | — | — |
| `setProxyURL` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L278) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L369) | [error](../tests/fixtures/cases.json#L9) [éxito](../tests/fixtures/cases.json#L10) | [error](../tests/fixtures/cases.json#L9) [éxito](../tests/fixtures/cases.json#L10) | [Lua](../tests/game/Smoke.lua#L140) | [XCTest](../tests/ios/StoreKitTests.m#L61) |
| `setPurchasesAreCompletedBy` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L373) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L509) | [error](../tests/fixtures/cases.json#L141) [éxito](../tests/fixtures/cases.json#L133) | [error](../tests/fixtures/cases.json#L141) [éxito](../tests/fixtures/cases.json#L133) | — | — |
| `setPushToken` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L391) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L548) | [éxito](../tests/fixtures/cases.json#L91) | [éxito](../tests/fixtures/cases.json#L91) | — | — |
| `setSimulatesAskToBuyInSandbox` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L395) | — | [éxito](../tests/fixtures/ios.json#L18) | — | — |
| `setSingularDeviceID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L406) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L563) | [éxito](../tests/fixtures/cases.json#L106) | [éxito](../tests/fixtures/cases.json#L106) | — | — |
| `setSolarEngineAccountID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L414) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L565) | [éxito](../tests/fixtures/cases.json#L116) | [éxito](../tests/fixtures/cases.json#L116) | — | — |
| `setSolarEngineDistinctID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L413) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L564) | [éxito](../tests/fixtures/cases.json#L115) | [éxito](../tests/fixtures/cases.json#L115) | — | — |
| `setSolarEngineVisitorID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L415) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L566) | [éxito](../tests/fixtures/cases.json#L117) | [éxito](../tests/fixtures/cases.json#L117) | — | — |
| `setTenjinAnalyticsInstallationID` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L400) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L557) | [éxito](../tests/fixtures/cases.json#L100) | [éxito](../tests/fixtures/cases.json#L100) | — | — |
| `setTrackedEvents` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L352) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L516) | [éxito](../tests/fixtures/cases.json#L83) | [éxito](../tests/fixtures/cases.json#L83) | — | — |
| `setVerboseLogs` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L381) | — | [éxito](../tests/fixtures/ios.json#L8) | — | — |
| `setViewFrame` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L361) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L494) | [error](../tests/fixtures/cases.json#L156) [éxito](../tests/fixtures/cases.json#L128) | [error](../tests/fixtures/cases.json#L156) [éxito](../tests/fixtures/cases.json#L128) | [Lua](../tests/game/Smoke.lua#L219) | — |
| `showCustomerCenterView` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L361) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L494) | [éxito](../tests/fixtures/cases.json#L157) | [éxito](../tests/fixtures/cases.json#L157) | [Lua](../tests/game/Smoke.lua#L221) | — |
| `showInAppMessages` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L349) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L483) | [éxito](../tests/fixtures/android.json#L13) | — | — | — |
| `showManageSubscriptions` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L345) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L482) | — | — | — | — |
| `showPaywallView` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L361) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L494) | [error](../tests/fixtures/cases.json#L132) [éxito](../tests/fixtures/cases.json#L125) | [error](../tests/fixtures/cases.json#L132) [éxito](../tests/fixtures/cases.json#L125) | [Lua](../tests/game/Smoke.lua#L217) | — |
| `showPriceConsentIfNeeded` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L524) | — | — | — | — |
| `spendVirtualCurrencies` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L371) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L505) | [error](../tests/fixtures/cases.json#L164) | [error](../tests/fixtures/cases.json#L164) | [Lua](../tests/game/Smoke.lua#L203) | — |
| `syncAmazonPurchase` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L376) | — | [sin soporte](../tests/fixtures/android.json#L9) | — | — | — |
| `syncAttributesAndOfferingsIfNeeded` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L333) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L471) | [éxito](../tests/fixtures/cases.json#L119) | [éxito](../tests/fixtures/cases.json#L119) | — | — |
| `syncPurchases` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L337) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L475) | [éxito](../tests/fixtures/cases.json#L39) | [éxito](../tests/fixtures/cases.json#L39) | — | — |
| `trackAdDisplayed` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L422) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L577) | [éxito](../tests/fixtures/cases.json#L170) | [éxito](../tests/fixtures/cases.json#L170) | — | — |
| `trackAdFailedToLoad` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L426) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L581) | [éxito](../tests/fixtures/cases.json#L174) | [éxito](../tests/fixtures/cases.json#L174) | — | — |
| `trackAdLoaded` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L425) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L580) | [éxito](../tests/fixtures/cases.json#L169) | [éxito](../tests/fixtures/cases.json#L169) | — | — |
| `trackAdOpened` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L423) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L578) | [éxito](../tests/fixtures/cases.json#L171) | [éxito](../tests/fixtures/cases.json#L171) | — | — |
| `trackAdRevenue` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L424) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L579) | [éxito](../tests/fixtures/cases.json#L172) | [éxito](../tests/fixtures/cases.json#L172) | — | — |
| `trackAdRewardEarnedUnverified` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L427) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L582) | [éxito](../tests/fixtures/cases.json#L175) | [éxito](../tests/fixtures/cases.json#L175) | — | — |
| `trackCustomPaywallImpression` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L360) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L493) | [éxito](../tests/fixtures/cases.json#L121) | [éxito](../tests/fixtures/cases.json#L121) | — | — |
| `trackRewardedAdPromptAccepted` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L429) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L584) | [éxito](../tests/fixtures/cases.json#L168) | [éxito](../tests/fixtures/cases.json#L168) | — | — |
| `trackRewardedAdPromptShown` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L428) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L583) | [éxito](../tests/fixtures/cases.json#L167) | [éxito](../tests/fixtures/cases.json#L167) | — | — |

## 40 eventos

| Evento | Emisor Android | Emisor iOS |
| --- | --- | --- |
| `accessTokenUpdated` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L322) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L451) |
| `authenticationError` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L321) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L450) |
| `checkpointErrorRequested` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L191) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L101) |
| `checkpointPaywallRequested` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L184) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L93) |
| `customerCenterCustomAction` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L225) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L225) |
| `customerCenterDismissed` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L151) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L77) |
| `customerCenterFeedback` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L215) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L215) |
| `customerCenterManageSubscriptions` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L219) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L200) |
| `customerCenterManagementOption` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L221) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L220) |
| `customerCenterPromotionalOffer` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L227) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L231) |
| `customerCenterRefundCompleted` | — | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L210) |
| `customerCenterRefundStarted` | — | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L205) |
| `customerCenterRestoreCompleted` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L217) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L192) |
| `customerCenterRestoreError` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L218) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L196) |
| `customerCenterRestoreStarted` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L216) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L188) |
| `customerInfoUpdated` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L261) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L256) |
| `debugEvent` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L264) | — |
| `log` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L292) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L387) |
| `paywallApprovalExpired` | [código](../plugins/native/RevenueCat/android/RCEmbedded.kt#L65) | [código](../plugins/native/RevenueCat/ios/JasperRCEmbedded.swift#L47) |
| `paywallDismissed` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L122) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L114) |
| `paywallExitOfferPresented` | — | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L139) |
| `paywallInteraction` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L208) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L168) |
| `paywallPurchaseCancelled` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L204) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L156) |
| `paywallPurchaseCompleted` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L202) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L148) |
| `paywallPurchaseError` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L203) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L172) |
| `paywallPurchaseInitiated` | [código](../plugins/native/RevenueCat/android/RCEmbedded.kt#L61) | [código](../plugins/native/RevenueCat/ios/JasperRCEmbedded.swift#L43) |
| `paywallPurchaseRequested` | [código](../plugins/native/RevenueCat/android/RCEmbedded.kt#L139) | [código](../plugins/native/RevenueCat/ios/JasperRCEmbedded.swift#L146) |
| `paywallPurchaseStarted` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L200) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L143) |
| `paywallRestoreCompleted` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L206) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L180) |
| `paywallRestoreError` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L207) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L184) |
| `paywallRestoreRequested` | [código](../plugins/native/RevenueCat/android/RCEmbedded.kt#L140) | [código](../plugins/native/RevenueCat/ios/JasperRCEmbedded.swift#L147) |
| `paywallRestoreStarted` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L205) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L176) |
| `paywallSizeChanged` | [código](../plugins/native/RevenueCat/android/RCEmbedded.kt#L160) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L134) |
| `paywallURLOpened` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L210) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L164) |
| `paywallWebCheckoutOpened` | [código](../plugins/native/RevenueCat/android/RCViews.kt#L209) | [código](../plugins/native/RevenueCat/ios/JasperRCViews.swift#L160) |
| `promotedPurchase` | — | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L263) |
| `purchaseCompleted` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L104) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L164) |
| `purchasesError` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L123) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L183) |
| `trackedEvent` | [código](../plugins/native/RevenueCat/android/JasperRevenueCat.kt#L263) | [código](../plugins/native/RevenueCat/ios/JasperRevenueCat.swift#L348) |
| `viewDismissed` | [código](../plugins/native/RevenueCat/android/RCEmbedded.kt#L77) | [código](../plugins/native/RevenueCat/ios/JasperRCEmbedded.swift#L73) |

## Migración desde Unity

Comparación con 75 nombres de métodos públicos distintos de `Purchases.cs` (78 declaraciones con sobrecargas). La tabla cubre la clase Purchases. Consulta la descripción de eventos, modelos, vistas y callbacks en la [referencia de la API](API.md).

| Método de Unity | Lua de JasperEngine | Notas |
| --- | --- | --- |
| [AddAttributionData](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L469) | `setAttributes` | Método obsoleto y vacío de Unity. Usa los setters de cada proveedor. |
| [CanMakePayments](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1405) | `canMakePayments` |  |
| [CheckTrialOrIntroductoryPriceEligibility](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L947) | `checkTrialOrIntroductoryPriceEligibility` |  |
| [CollectDeviceIdentifiers](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1377) | `collectDeviceIdentifiers` |  |
| [Configure](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L195) | `configure` |  |
| [EnableAdServicesAttributionTokenCollection](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L909) | `enableAdServicesAttributionTokenCollection` |  |
| [GenerateRewardVerificationToken](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L784) | `generateRewardVerificationToken` |  |
| [GetAdRewards](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L720) | `getAdRewards` |  |
| [GetAmazonLWAConsentStatus](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1443) | `getAmazonLWAConsentStatus` |  |
| [GetAppUserId](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L552) | `getAppUserID` |  |
| [GetCachedVirtualCurrencies](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1547) | `getCachedVirtualCurrencies` |  |
| [GetCurrentOfferingForPlacement](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L688) | `getCurrentOfferingForPlacement` |  |
| [GetCustomerInfo](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L631) | `getCustomerInfo` |  |
| [GetEligibleWinBackOffersForPackage](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1600) | `getEligibleWinBackOffers` | Usa `packageParams` |
| [GetEligibleWinBackOffersForProduct](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1584) | `getEligibleWinBackOffers` | Usa `productIdentifier` |
| [GetOfferings](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L682) | `getOfferings` |  |
| [GetProducts](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L274) | `getProducts` |  |
| [GetPromotionalOffer](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1467) | `getPromotionalOffer` |  |
| [GetStorefront](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L235) | `getStorefront` |  |
| [GetVirtualCurrencies](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1533) | `getVirtualCurrencies` |  |
| [InvalidateCustomerInfoCache](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L975) | `invalidateCustomerInfoCache` |  |
| [InvalidateVirtualCurrenciesCache](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1569) | `invalidateVirtualCurrenciesCache` |  |
| [IsAnonymous](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L561) | `isAnonymous` |  |
| [IsConfigured](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L570) | `isConfigured` | Función síncrona de Lua |
| [LogIn](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L506) | `logIn` |  |
| [LogOut](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L531) | `logOut` |  |
| [OverridePreferredUILocale](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L958) | `overridePreferredLocale` | Usa `locale` |
| [ParseAsWebPurchaseRedemption](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1510) | `isWebPurchaseRedemptionURL` | Pasa la misma URL a `redeemWebPurchase` |
| [PollRewardVerification](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L802) | `pollRewardVerification` |  |
| [PresentCodeRedemptionSheet](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L984) | `presentCodeRedemptionSheet` |  |
| [PurchaseDiscountedPackage](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L420) | `purchasePackage` | Apple `signedDiscountHandle` |
| [PurchaseDiscountedProduct](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L355) | `purchaseProduct` | Apple `signedDiscountHandle` |
| [PurchasePackage](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L390) | `purchasePackage` |  |
| [PurchasePackageWithWinBackOffer](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1626) | `purchasePackage` | Apple `winBackOfferID` |
| [PurchaseProduct](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L323) | `purchaseProduct` |  |
| [PurchaseProductWithWinBackOffer](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1613) | `purchaseProduct` | Apple `winBackOfferID` |
| [PurchaseSubscriptionOption](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L426) | `purchaseSubscriptionOption` |  |
| [RecordPurchase](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1008) | `recordPurchase` |  |
| [RedeemWebPurchase](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1520) | `redeemWebPurchase` |  |
| [RestorePurchases](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L462) | `restorePurchases` |  |
| [SetAd](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1286) | `setAd` |  |
| [SetAdGroup](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1275) | `setAdGroup` |  |
| [SetAdjustID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1120) | `setAdjustID` |  |
| [SetAirshipChannelID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1206) | `setAirshipChannelID` |  |
| [SetAllowSharingStoreAccount](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L541) | `setAllowSharingStoreAccount` |  |
| [SetAppsFlyerConversionData](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1322) | `setAppsFlyerConversionData` |  |
| [SetAppsflyerID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1132) | `setAppsflyerID` |  |
| [SetAttributes](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1038) | `setAttributes` |  |
| [SetCampaign](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1264) | `setCampaign` |  |
| [SetCleverTapID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1218) | `setCleverTapID` |  |
| [SetCreative](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1308) | `setCreative` |  |
| [SetDebugLogsEnabled](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L582) | `setLogLevel` | Elige `DEBUG` o `INFO` |
| [SetDisplayName](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1094) | `setDisplayName` |  |
| [SetEmail](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1066) | `setEmail` |  |
| [SetFBAnonymousID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1144) | `setFBAnonymousID` |  |
| [SetFirebaseAppInstanceID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1242) | `setFirebaseAppInstanceID` |  |
| [SetKeyword](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1297) | `setKeyword` |  |
| [SetLogHandler](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L614) | `setLogHandler` |  |
| [SetLogLevel](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L591) | `setLogLevel` |  |
| [SetMediaSource](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1253) | `setMediaSource` |  |
| [SetMixpanelDistinctID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1230) | `setMixpanelDistinctID` |  |
| [SetMparticleID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1156) | `setMparticleID` |  |
| [SetOnesignalID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1168) | `setOnesignalID` |  |
| [SetOnesignalUserID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1180) | `setOnesignalUserID` |  |
| [SetPhoneNumber](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1080) | `setPhoneNumber` |  |
| [SetPushToken](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1108) | `setPushToken` |  |
| [SetSimulatesAskToBuyInSandbox](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1021) | `setSimulatesAskToBuyInSandbox` |  |
| [SetSingularDeviceID](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1194) | `setSingularDeviceID` |  |
| [Setup](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L161) | `configure` | Alias anterior |
| [ShowInAppMessages](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1478) | `showInAppMessages` |  |
| [SyncAmazonPurchase](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L899) | `syncAmazonPurchase` |  |
| [SyncAttributesAndOfferingsIfNeeded](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L694) | `syncAttributesAndOfferingsIfNeeded` |  |
| [SyncObserverModeAmazonPurchase](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L879) | `syncAmazonPurchase` | Alias anterior, solo Amazon |
| [SyncPurchases](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L831) | `syncPurchases` |  |
| [TrackCustomPaywallImpression](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/Purchases.cs#L1492) | `trackCustomPaywallImpression` |  |

## Configuración de Unity

Indica la clave pública en `apiKey`. Pasa las opciones directamente a `configure`.

| Método de Builder | Opción Lua |
| --- | --- |
| [SetAppUserId](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L134) | `appUserID` |
| [SetAutomaticDeviceIdentifierCollectionEnabled](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L205) | `deviceIdentifierCollectionMode` |
| [SetDangerousSettings](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L159) | `autoSyncPurchases` |
| [SetDeviceIdentifierCollectionMode](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L216) | `deviceIdentifierCollectionMode` |
| [SetDiagnosticsEnabled](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L193) | `diagnosticsEnabled` |
| [SetEnableExternalPurchasesInSimulator](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L255) | `enableExternalPurchasesInSimulator` |
| [SetEntitlementVerificationMode](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L177) | `verificationMode` |
| [SetPendingTransactionsForPrepaidPlansEnabled](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L183) | `pendingTransactionsForPrepaidPlansEnabled` |
| [SetPreferredUILocaleOverride](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L226) | `preferredLocale` |
| [SetPurchasesAreCompletedBy](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L140) | `purchasesAreCompletedBy + storeKitVersion` |
| [SetShouldShowInAppMessagesAutomatically](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L171) | `shouldShowInAppMessagesAutomatically` |
| [SetStoreKitVersion](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L165) | `storeKitVersion` |
| [SetUseAmazon](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L153) | `store = "AMAZON"` |
| [SetUseExternalPurchaseCustomLinks](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L241) | `useExternalPurchaseCustomLinks` |
| [SetUserDefaultsSuiteName](https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/PurchasesConfiguration.cs#L147) | `userDefaultsSuiteName` |
