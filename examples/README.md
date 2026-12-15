# Ejemplos con parámetros de tu juego

El [instalador](../INTEGRATION.md) copia el SDK de producción. Para usar estos ejemplos copia los módulos que necesites a la misma carpeta Lua que `revenuecat.lua`. Los nombres de campos y códigos de error de las llamadas al SDK están en [API.md](../docs/API.md).

## Controlador de tienda y saldo local

Usa una instancia de [Store](store.lua) en un controlador que sobreviva a los cambios de escena. En este ejemplo `settings` contiene las claves públicas por plataforma, el ID de la cuenta si existe, el nombre del entitlement y el catálogo de consumibles. El catálogo asigna unidades a cada `productIdentifier` de la tienda actual. No incluyas suscripciones, compras permanentes ni productos que acrediten monedas gestionadas por RevenueCat.

```lua
local Store = require("store")
local wallet = require("wallet")

local function createStore(settings, profiles, ui)
    local store
    local function onPurchase(result, account)
        local tx = result.transaction
        if not tx or not tx.productIdentifier then
            return ui.reconcile("missing_transaction", result, account)
        end
        local catalog = settings.consumables
        if not catalog[tx.productIdentifier] then return end
        local slot = profiles.slotFor(account, settings.environment, "coins")
        if not slot then return ui.reconcile("missing_profile", result, account) end
        wallet.credit(slot, catalog, result, function(balance, failure, applied)
            if failure then return ui.reconcile(failure, result, account) end
            if store.ready and store.accountID == account then
                ui.showBalance(balance, applied)
            end
        end)
    end
    store = Store.new({
        publicKeys = settings.publicKeys,
        appUserID = settings.appUserID,
        entitlement = settings.entitlement,
        onPurchase = onPurchase
    }, ui.setAccess)
    store:start(function(info, failure)
        if failure then return ui.showError(failure) end
        ui.enableShop()
    end)
    return store
end
```

`profiles` y `ui` son adaptadores del juego. Diseña `slotFor` para devolver siempre el mismo slot para la misma cuenta, entorno y tipo de saldo. No reutilices un slot en otra cuenta. JasperEngine nightly-20261213 permite entre 1 y 48 caracteres de `a-z`, `0-9`, `_` y `-`. Usa una asociación persistente con un ID de perfil local válido. Convertir a minúsculas, recortar o sustituir caracteres del ID externo puede hacer que dos cuentas compartan saldo.

`ui.reconcile` debe conservar el contexto de la operación pendiente y ofrecer una vía de recuperación sin repetir el pago. No vuelques el resultado a un log. Usa `applied` para mostrar una animación de abono nuevo. Actualiza la cifra del saldo con `balance` incluso si el recibo era repetido. [El monedero](wallet.lua) no cubre pérdida de datos, reinstalación ni concurrencia entre dispositivos. Consulta [los límites](../docs/LIMITS.md#consumibles-y-saldo).

## Mostrar, comprar y restaurar

```lua
local function showShop(store, placement, ui)
    store:shop(placement, function(rows, failure)
        if failure == "hidden" then return ui.hideShop() end
        if failure then return ui.showError(failure) end
        for _, row in ipairs(rows) do
            ui.addButton(row.title, row.price, function()
                store:buy(row, function(result, code, account)
                    if store.accountID ~= account and account then return end
                    if code == "user_cancelled" then return ui.dismissProgress() end
                    if code == "payment_pending" then return ui.showPending() end
                    if code then return ui.showError(code) end
                    ui.dismissProgress()
                end)
            end)
        end
    end)
end
```

- `store:start(done)` configura una vez o consulta el estado de la instancia ya configurada. Si el juego solicita un invitado y hay una sesión identificada, espera un cierre de sesión explícito. Tras resolver la identidad, `store.accountID` contiene el ID de la sesión, también para invitados. Si aún no hay instancia de RevenueCat y falta la clave de la plataforma, devuelve `missing_public_key`.
- `store:shop(placement, done)` devuelve `rows, code, offering`. Conserva el paquete original en cada fila. Tras cambiar de cuenta o cerrar el controlador, una fila previa da `reload_shop`.
- `store:buy(row, done)` requiere una pulsación explícita. `onPurchase` recibe el primer resultado de éxito del evento correspondiente a la llamada o del callback. Está separado de `done(result, code, account)`, que informa a la UI. La persistencia puede terminar después de `done`. La clave de la transacción se deduplica aunque se reintente el guardado. Para compras de un paywall de RevenueCat conecta además `paywallPurchaseCompleted` a la misma lógica con la cuenta de esa presentación.
- Para exigir una autorización antes de llamar a RevenueCat, añade `authorize = function(package, account, respond) ui.confirm(package.product, account, respond) end` a la configuración de `Store.new`. Solo `respond(true)` inicia el pago. Responde con `false` al cancelar o caducar tu diálogo. Si cierras la tienda antes de responder, llama a `store:cancelApproval()`. Si el diálogo falla antes de responder o se cancela, el controlador rechaza la solicitud con `approval_denied` e ignora respuestas posteriores. Esta opción se aplica a los botones del juego que usan `store:buy`. El [aviso de inicio de una plantilla de RevenueCatUI](../docs/API.md#paywalls-y-customer-center) depende de la vista que se llegue a mostrar.
- `store:restore(done)` llama a la restauración desde una acción explícita. `store:refresh(done)` obtiene datos actuales al reanudar. Las dos operaciones entregan `info, code` y actualizan `ui.setAccess(active, info)`.
- `store:switch(id, done)` cambia de cuenta. `store:switch(nil, done)` cierra la sesión. Deshabilita la UI previa, espera el resultado y carga solo los datos del perfil nuevo. Si falla el cambio, resuelve el error y vuelve a elegir cuenta.
- `store:close()` elimina el listener del controlador. Una compra ya lanzada puede terminar después del cierre. Mantén disponible el adaptador de persistencia hasta recibir su resultado.

## Beneficio diario

Usa un slot separado y aplica el beneficio al día UTC de la respuesta válida. Un callback puede ejecutarse cuando ya se ha cambiado de perfil.

```lua
local function claimDaily(store, settings, profiles, done)
    local account = store.accountID
    store:refresh(function(info, failure)
        if failure then return done(nil, failure) end
        if not account or account ~= store.accountID then return done(nil, "identity_changed") end
        local slot = profiles.slotFor(account, settings.environment, "daily")
        if not slot then return done(nil, "missing_profile") end
        wallet.daily(slot, settings.entitlement, settings.dailyUnits, info,
            function(balance, problem, applied)
                done(balance, problem, applied, account)
            end)
    end)
end
```

Comprueba la cuenta de la respuesta antes de reflejar ese saldo en pantalla. El ejemplo escribe el bono en su propio monedero. Si un juego desea un saldo compartido necesita guardar el día y el importe dentro de la misma actualización del monedero de destino.

## Otros flujos

[flows.lua](flows.lua) muestra paywalls condicionales, el aviso de inicio de la plantilla, lógica de compra propia, opciones de Google Play, promociones y ofertas de vuelta de Apple, canje web y checkpoints. Usa un único responsable de compra por flujo. Para probar sin credenciales consulta el [proyecto sin configuración](smoke) y las [escenas de integración](../docs/TESTING.md).
