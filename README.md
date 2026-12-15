# RevenueCat para JasperEngine

Plugin nativo de iOS y Android con una API Lua común. Sirve para vender suscripciones, compras permanentes y consumibles, restaurar compras y presentar la interfaz de RevenueCat. El juego aporta claves públicas, identidad, placements, productos y opciones en ejecución. No requiere alojar ningún servicio adicional.

Probado con **JasperEngine nightly-20261213**, [Purchases Hybrid Common 21.9.1](https://github.com/RevenueCat/purchases-hybrid-common/tree/21.9.1), [Android 11.10.0](https://github.com/RevenueCat/purchases-android/tree/11.10.0) e [iOS 5.110.0](https://github.com/RevenueCat/purchases-ios/tree/5.110.0). La capa híbrida es la oficial de RevenueCat.

## Instalación rápida

Desde este repositorio, con Python 3.9 o posterior, ejecuta las dos órdenes siguientes.

```sh
python3 tools/install.py /ruta/al/juego
python3 tools/install.py /ruta/al/juego --check
```

El instalador lee `luaDir` de `project.yaml` y copia `revenuecat.lua` y `plugins/native/RevenueCat`. No modifica la configuración del juego. Comprueba Android min SDK 24, target SDK 36 e iOS 15.0. Exporta el proyecto de nuevo y compila desde fuentes. Las dependencias se incorporan mediante `plugin.yaml`. Consulta la [guía de instalación y actualización](INTEGRATION.md).

## Primera llamada

Usa un controlador persistente del juego. Llama a `startBilling` una vez con la clave **pública** de cada plataforma, un ID de jugador estable si existe y el identificador de acceso de tu proyecto. Si omites el ID, RevenueCat gestiona la identidad anónima.

```lua
local rc = require("revenuecat")

local function startBilling(publicKeys, playerId, entitlement, onAccess, onError)
    if not rc.isAvailable() then return onError("unavailable") end
    local function apply(info)
        onAccess(rc.hasEntitlement(info, entitlement), info)
    end
    local ready = false
    local token = rc.on("customerInfoUpdated", function(info)
        if ready then apply(info) end
    end)
    local function configured(state, message, code)
        if code == "already_configured" then return rc.getState(configured) end
        if code then rc.off(token) return onError(code) end
        if (playerId and state.appUserID ~= playerId) or (not playerId and not state.isAnonymous) then
            rc.off(token)
            return onError("user_mismatch")
        end
        ready = true
        rc.getCustomerInfo(function(info, err, failure)
            if failure then return onError(failure) end
            apply(info)
        end)
    end
    if rc.isConfigured() then
        rc.getState(configured)
    else
        rc.configure({
            apiKey = publicKeys[rc.platform()],
            appUserID = playerId,
            deviceIdentifierCollectionMode = "MANUAL_ONLY",
            adTrackingEnabled = false
        }, configured)
    end
    return token
end
```

Cuando el controlador se destruya, llama a `rc.off(token)`. Para cambiar de cuenta usa `logIn` o `logOut`. [RevenueCat recomienda configurar una vez](https://www.revenuecat.com/docs/getting-started/configuring-sdk).

## Una tienda sin productos fijos

```lua
local function openShop(placement, addButton, hideShop, onPurchase, onError)
    rc.getCurrentOfferingForPlacement({placementIdentifier = placement}, function(offer, _, code)
        if code then return onError(code) end
        if not offer then return hideShop() end
        for _, pkg in ipairs(offer.availablePackages) do
            local product = pkg.product
            addButton(product.title, product.priceString, function()
                rc.purchasePackage(rc.packageParams(pkg), onPurchase)
            end)
        end
    end)
end
```

`addButton` es la función de la interfaz del juego. Debe ejecutar la compra únicamente tras la pulsación del jugador. `rc.packageParams` conserva la oferta, el placement y la regla de segmentación. También envía el producto mostrado. Si el catálogo ya no coincide y recibes `product_unavailable`, actualiza la tienda y espera una nueva pulsación. Para mostrar la interfaz nativa usa `rc.presentPaywall(rc.paywallParams(offer), callback)`.

**Consumibles.** Usa `rc.transactionKey(result)` y guarda la clave y el saldo en una misma operación. Atiende tanto los errores como `user_cancelled` y `payment_pending` sin conceder nada. La restauración y las actualizaciones de cliente no son compras nuevas. Lee las [garantías y límites](docs/LIMITS.md) antes de publicar.

## Recursos

- [Instalación, plataformas, versiones y solución de problemas](INTEGRATION.md)
- [Referencia de parámetros, resultados, eventos y errores](docs/API.md)
- [Matriz de cobertura con enlaces al código, los casos de prueba y la migración desde Unity](docs/COVERAGE.md)
- [Inventario de las API nativas de Android, iOS y la interfaz de Unity](docs/NATIVE.md)
- [Pruebas reproducibles sin cargos ni credenciales](docs/TESTING.md)
- [Guía breve para agentes de IA](docs/AI.md)
- [Cómo conectar el controlador de tienda, los perfiles y el monedero](examples/README.md)
- [Controlador de tienda](examples/store.lua), [monedero local y bono diario](examples/wallet.lua), [ejemplos de interfaz y ofertas](examples/flows.lua) y [proyecto JasperEngine de prueba](examples/smoke)

Los ficheros de `tests/` interceptan las solicitudes dentro de aplicaciones de prueba aisladas. El instalador solo copia el SDK de producción.
