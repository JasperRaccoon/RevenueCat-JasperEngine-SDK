"""Reproducible inventory of the native entry points and Unity UI used for the compatibility review."""
import hashlib
import json
from pathlib import Path
import re

SOURCES = {
    'android': ('purchases-android', '11.10.0', [
        'purchases/src/defaults/kotlin/com/revenuecat/purchases/Purchases.kt',
        'purchases/src/main/kotlin/com/revenuecat/purchases/PurchasesConfiguration.kt',
        'purchases/src/main/kotlin/com/revenuecat/purchases/PurchaseParams.kt',
    ]),
    'ios': ('purchases-ios', '5.110.0', [
        'Sources/Purchasing/Purchases/PurchasesType.swift',
        'Sources/Purchasing/Purchases/Purchases.swift',
        'Sources/Purchasing/Purchases/Attribution.swift',
        'Sources/Purchasing/Purchases/PurchaseParams.swift',
        'Sources/Purchasing/Configuration.swift',
        'Sources/Support/PurchasesDiagnostics.swift',
    ]),
    'unity': ('purchases-unity', '11.4.0', [
        'RevenueCatUI/Scripts/' + stem + '.cs' for stem in (
            'PaywallsPresenter', 'PaywallsBehaviour', 'PaywallListener', 'PurchaseLogic',
            'CustomerCenterPresenter', 'CustomerCenterCallbacks', 'Checkpoints')
    ])
}


def declarations(file):
    source = file.read_text(encoding='utf-8')
    hits = {}
    public = False
    lines = source.splitlines()
    for number, line in enumerate(lines, 1):
        if line.startswith(('//', '/*')) or line.lstrip().startswith(('/', '*')):
            continue
        if file.suffix == '.kt':
            # Include SDK-internal annotations on public JVM functions so we can mark the exceptions explicitly.
            selector = 'fun' if file.name != 'Purchases.kt' else '(?:fun|var|val)'
            match = re.match(r'^ +public (?:open |actual |override )*' + selector + r' (\w+)', line)
        elif file.suffix == '.cs':
            match = re.match(r'^ +public (?:static )?(?:async )?(?:Task\S*|Action.*?|void|UnityEvent|Perform\w+Handler) (\w+)[ ({]', line)
        elif file.name in {'PurchaseParams.swift', 'Configuration.swift'}:
            match = re.search(r'\bpublic func with\(\s*(\w+)(?: \w+)?:', '\n'.join(lines[number-1:number+2]))
            if 'public func with(' not in line:
                continue
        elif file.name == 'PurchasesDiagnostics.swift':
            match = re.search(r'\bpublic func (\w+)', line)
        else:
            if line.startswith(('public protocol ', 'public extension ')):
                public = True
            if line.startswith('}'):
                public = False
            if not public and 'public ' not in line:
                continue
            if file.name == 'PurchasesType.swift' and not public:
                continue
            if file.name == 'Attribution.swift' and not public:
                continue
            if 'let ' in line and 'public let ' not in line:
                continue
            match = re.match(r'^ +(?:@\w+(?:\([^)]*\))? |static |class |public |final |nonisolated )*(?:var|func|let) (\w+)', line)
        if match:
            hits.setdefault(match[1], number)
    if not hits:
        raise ValueError(f'No public API declarations detected in {file}')
    return {'sha256': hashlib.sha256(source.encode()).hexdigest(), 'members': dict(sorted(hits.items()))}


def snapshot(kind, directory):
    repo, tag, paths = SOURCES[kind]
    return {'repository': repo, 'tag': tag, 'files': {path: declarations(directory / path) for path in paths}}


def encoded(index):
    return json.dumps(index, ensure_ascii=False, indent=2) + '\n'


# Canonical Lua entry point for aliases, properties, and SDK-owned callbacks.
ALIASES = {
    'adTracker': ('setAdTrackingEnabled', 'También trackAd… y trackRewardedAd…'),
    'allowSharingPlayStoreAccount': ('setAllowSharingStoreAccount', 'Compatibilidad'),
    'allowSharingAppStoreAccount': ('setAllowSharingStoreAccount', 'Compatibilidad'),
    'appUserID': ('getAppUserID', 'También configure y logIn'),
    'attributesForCurrentUser': ('getAttributesForCurrentUser', ''),
    'authentication': ('logInWithIdentity', 'También getCurrentAccessToken y setAuthenticationListener'),
    'cachedVirtualCurrencies': ('getCachedVirtualCurrencies', ''),
    'createTicket': ('presentCustomerCenter', 'Interna de RevenueCatUI. Envío mediante la interfaz de soporte'),
    'createSupportTicket': ('presentCustomerCenter', 'Interna de RevenueCatUI. Envío mediante la interfaz de soporte'),
    'currentConfiguration': ('getState', 'Resumen sin clave ni objetos del host'),
    'customerCenterListener': ('presentCustomerCenter', 'Eventos customerCenter…'),
    'debugEventListener': ('setDebugEvents', ''),
    'debugLogsEnabled': ('setLogLevel', 'DEBUG o INFO'),
    'finishTransactions': ('setPurchasesAreCompletedBy', 'REVENUECAT o MY_APP'),
    'frameworkVersion': ('getState', 'frameworkVersion'),
    'getNonSubscriptionSkus': ('getProducts', 'INAPP'),
    'getPackagesForPurchase': ('purchasePackage', 'Resolución interna de paquetes y complementos'),
    'getStorefrontCountryCode': ('getStorefront', 'countryCode'),
    'getSubscriptionSkus': ('getProducts', 'SUBS'),
    'logHandler': ('setLogHandler', ''),
    'logLevel': ('setLogLevel', 'Consultar con getState'),
    'overridePreferredUILocale': ('overridePreferredLocale', ''),
    'parseAsWebPurchaseRedemption': ('isWebPurchaseRedemptionURL', 'Usar la URL original en redeemWebPurchase'),
    'platformInfo': ('configure', 'El puente identifica JasperEngine y su versión'),
    'preferredUILocaleOverride': ('overridePreferredLocale', ''),
    'preferredLocaleOverride': ('overridePreferredLocale', ''),
    'proxyURL': ('setProxyURL', 'Consultar con getProxyURL'),
    'purchase': ('purchaseProduct', 'También purchasePackage y purchaseSubscriptionOption en Android'),
    'purchaseWithParams': ('purchasePackage', 'También purchaseProduct'),
    'purchasesAreCompletedBy': ('setPurchasesAreCompletedBy', 'También configure y getState'),
    'removeUpdatedCustomerInfoListener': ('off', 'Retira solo el receptor de Lua'),
    'showInAppMessagesIfNeeded': ('showInAppMessages', ''),
    'spendVirtualCurrency': ('spendVirtualCurrencies', 'Un único código en amounts'),
    'store': ('getState', 'store'),
    'storefrontCountryCode': ('getStorefront', 'countryCode'),
    'storefrontLocale': ('getStorefrontLocale', ''),
    'syncObserverModeAmazonPurchase': ('syncAmazonPurchase', 'Alias anterior'),
    'trackedEventListener': ('setTrackedEvents', ''),
    'updatedCustomerInfoListener': ('customerInfoUpdated', 'Evento'),
    'adRewards': ('getAdRewards', ''),
    'addAttributionData': ('setAttributes', 'API anterior. Usar setters del proveedor'),
    'attribution': ('setAttributes', 'Más setters en el inventario de Attribution'),
    'beginRefundRequest': ('beginRefundRequestForProduct', 'También beginRefundRequestForEntitlement'),
    'cachedCustomerInfo': ('getCustomerInfo', 'CACHE_ONLY'),
    'cachedOfferings': ('getCachedOfferings', ''),
    'checkTrialOrIntroDiscountEligibility': ('checkTrialOrIntroductoryPriceEligibility', ''),
    'customerInfo': ('getCustomerInfo', ''),
    'customerInfoStream': ('customerInfoUpdated', 'Evento'),
    'delegate': ('customerInfoUpdated', 'También promotedPurchase y shouldShowPriceConsent'),
    'eligiblePromotionalOffers': ('getEligiblePromotionalOffers', ''),
    'eligibleWinBackOffers': ('getEligibleWinBackOffers', ''),
    'eventsListener': ('setTrackedEvents', ''),
    'loadCustomerCenter': ('presentCustomerCenter', 'Carga interna de la UI'),
    'offerings': ('getOfferings', ''),
    'products': ('getProducts', ''),
    'promotionalOffer': ('getPromotionalOffer', ''),
    'setPushTokenString': ('setPushToken', 'Token en texto'),
    'showStoreMessages': ('showInAppMessages', ''),
    'simulatesAskToBuyInSandbox': ('setSimulatesAskToBuyInSandbox', ''),
    'storeFrontCountryCode': ('getStorefront', 'countryCode'),
    'storeFrontLocale': ('getStorefrontLocale', ''),
    'useExternalPurchaseCustomLinks': ('configure', 'useExternalPurchaseCustomLinks'),
    'verboseLogs': ('setVerboseLogs', ''),
    'virtualCurrencies': ('getVirtualCurrencies', ''),
    'testSDKHealth': ('checkSDKHealth', 'Obsoleto. Compatibilidad con dependencias sin checkSDKHealth'),
    'healthReport': ('getSDKHealthReport', 'Solo iOS con DEBUG de Swift y de Clang'),
}

EXCEPTIONS = {
    'close': 'Ciclo de vida del singleton gestionado por el proceso',
    'currentActivity': 'Objeto del host Android',
    'service': 'ExecutorService del host Android',
    'equals': 'Comparación de objetos JVM',
    'hashCode': 'Identidad de objetos JVM',
    'forceUniversalAppStore': 'Migración de aplicaciones macOS',
    'confirmInWindow': 'Ventana AppKit de macOS',
    'metadata': 'Requiere ENABLE_TRANSACTION_METADATA',
    'promotionalOfferOptions': 'Requiere ENABLE_CUSTOM_ENTITLEMENT_COMPUTATION',
    'verboseLogHandler': 'El evento log utiliza el handler estándar',
    'track': 'Eventos de interfaz emitidos por RevenueCatUI',
}
for key in ('shared sharedInstance sharedInstanceOrNull').split():
    EXCEPTIONS[key] = 'Singleton nativo. Comprobar isConfigured'
for key in ('isPurchaseAllowedByRestoreBehavior configureInCustomEntitlementsComputationMode switchUser').split():
    EXCEPTIONS[key] = 'Requiere ENABLE_CUSTOM_ENTITLEMENT_COMPUTATION'
for key in ('fileRepository getCachedFontFamilyOrStartDownload failedToLoadFontWithConfig paywallImageDownloadSession '
            'internalCpManagerSlot internalProductEntitlementMapping internalSimulatedHostFailures apiKey '
            'cachePurchaseData clearCachedPurchaseData cachedProductEntitlementMapping configuredStoreEnvironment '
            'installationMethod isUIPreviewMode preferredLocales remoteConfigEnabled subscriptionHistoryTracker').split():
    EXCEPTIONS[key] = 'Estado, caché o implementación interna de RevenueCat'
for key in ('cachedWorkflow getOrCreateCheckpointsManager lastStandardCheckpointBackgroundDate resolveBranch '
            'resolveCheckpoint workflow workflowPreview').split():
    EXCEPTIONS[key] = 'Interna del flujo nativo de checkpoints y paywalls'
for key in ('startHostedCheckout pollHostedCheckout prepareExternalPurchaseLink presentationContext').split():
    EXCEPTIONS[key] = 'Interna de RevenueCatUI. Gestionada durante la presentación o el pago'

OPTIONS = {
    'automaticDeviceIdentifierCollectionEnabled': 'deviceIdentifierCollectionMode',
    'dangerousSettings': 'autoSyncPurchases',
    'entitlementVerificationMode': 'verificationMode',
    'informationalVerificationModeAndDiagnosticsEnabled': 'verificationMode + diagnosticsEnabled',
    'observerMode': 'purchasesAreCompletedBy',
    'preferredUILocaleOverride': 'preferredLocale',
    'showInAppMessagesAutomatically': 'shouldShowInAppMessagesAutomatically',
    'showStoreMessagesAutomatically': 'shouldShowInAppMessagesAutomatically',
    'userDefaults': 'userDefaultsSuiteName',
    'oldProductId': 'googleOldProductId',
    'isPersonalizedPrice': 'googleIsPersonalizedPrice',
    'replacementMode': 'storeReplacementMode',
    'promotionalOffer': 'signedDiscountHandle',
    'winBackOffer': 'winBackOfferID',
}

CENTER = {
    'OnCustomActionSelected': 'customerCenterCustomAction',
    'OnFeedbackSurveyCompleted': 'customerCenterFeedback',
    'OnManagementOptionSelected': 'customerCenterManagementOption',
    'OnPromotionalOfferSucceeded': 'customerCenterPromotionalOffer',
    'OnRefundRequestCompleted': 'customerCenterRefundCompleted',
    'OnRefundRequestStarted': 'customerCenterRefundStarted',
    'OnRestoreCompleted': 'customerCenterRestoreCompleted',
    'OnRestoreFailed': 'customerCenterRestoreError',
    'OnRestoreStarted': 'customerCenterRestoreStarted',
    'OnShowingManageSubscriptions': 'customerCenterManageSubscriptions',
}


def target(file, name, methods):
    if file == 'PaywallListener.cs':
        return 'paywall' + name[2:].replace('Url', 'URL'), 'Evento'
    if file == 'CustomerCenterCallbacks.cs':
        return CENTER[name], 'Evento'
    if file == 'PaywallsBehaviour.cs' and name.startswith('On'):
        return 'paywallDismissed', 'Resultado ' + re.sub(r'([a-z])([A-Z])', r'\1_\2', name[2:]).upper()
    if name == 'Present':
        return ('presentCustomerCenter' if file == 'CustomerCenterPresenter.cs' else 'presentPaywall'), ''
    if name == 'PresentIfNeeded':
        return 'presentPaywallIfNeeded', ''
    if name in ('Checkpoint', 'SetPaywallPresenter'):
        return 'presentCheckpoint', 'Use useCustomPaywallPresenter para el presentador del juego'
    if name in ('PerformPurchase', 'PerformRestore'):
        return 'resolvePaywallRequest', 'Vista incrustada con customPurchaseLogic'
    if name in EXCEPTIONS:
        return None, EXCEPTIONS[name]
    if file in ('PurchaseParams.kt', 'PurchaseParams.swift', 'PurchasesConfiguration.kt', 'Configuration.swift'):
        op = 'purchaseProduct' if file.startswith('PurchaseParams') else 'configure'
        if name == 'build':
            return op, 'Construcción interna'
        if name == 'platformInfo':
            return op, 'Identificación del puente'
        if name == 'confirmInScene':
            return op, 'Escena de la ventana del motor cuando está disponible'
        return op, 'Opción ' + OPTIONS.get(name, name)
    return ALIASES.get(name, (methods.get(name.lower(), name), ''))

def inventory(index, groups, events, facade, check):
    lines = [
        '# Inventario de las APIs nativas y Unity UI', '',
        'Generado por `python3 tools/check.py --write`. La [matriz del puente](COVERAGE.md) enlaza cada operación '
        'con el código de Android e iOS y los casos directos. [Verificación de las fuentes](TESTING.md).', '',
        'Cada fila corresponde a un nombre distinto en el archivo indicado. Se agrupan las sobrecargas y se '
        'enlaza la primera declaración detectada. Se incluyen propiedades públicas, opciones de construcción y '
        'nombres reservados por el proveedor en los archivos enumerados. El guion identifica una función '
        'interna, delegada o fuera de la variante móvil. Las equivalencias describen el punto de entrada Lua '
        'y no garantizan la elegibilidad de un usuario, la disponibilidad de la tienda ni una prueba real de pago.',
        '', 'La lista se extrae de las declaraciones de las clases y protocolos indicados. No cuenta '
        'todos los tipos auxiliares, métodos privados, extensiones externas o constructores como funciones de compra. '
        'Consulta también [las restricciones por plataforma](LIMITS.md).', ''
    ]
    for kind, (repo, version, paths) in SOURCES.items():
        group = index[kind]
        check(group['repository'] == repo and group['tag'] == version, 'Unexpected SDK release ' + kind)
        check(list(group['files']) == paths, 'Unexpected upstream files ' + kind)
        lines.extend([f'## {repo} {version}', ''])
        active = ('android', 'ios') if kind == 'unity' else (kind,)
        available = set(groups['shared']) | {'isConfigured', 'off'}
        for platform in active:
            available.update(groups[platform])
            available.update(events[platform])
        methods = {m.lower(): m for m in available}
        for path, spec in group['files'].items():
            file = Path(path).name
            url = f'https://github.com/RevenueCat/{repo}/blob/{version}/{path}'
            lines.extend([f'### {file}', '', '| API | Entrada Lua | Alcance |', '| --- | --- | --- |'])
            for name, line in spec['members'].items():
                action, details = target(file, name, methods)
                if action:
                    check(action in available, f'Missing mapping for {file} {name} -> {action}')
                if details.startswith('Opción '):
                    for key in details.split()[1::2]:
                        check(key in facade, f'Unknown option {key} for {file} {name}')
                entry = f'`{action}`' if action else '—'
                lines.append(f'| [{name}]({url}#L{line}) | {entry} | {details} |')
            lines.append('')
    return '\n'.join(lines)
