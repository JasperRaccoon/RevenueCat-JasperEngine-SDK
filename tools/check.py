#!/usr/bin/env python3
"""Check platform dispatch, SDK pins, type hints, upstream mapping and coverage links."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import sys
import surface

ROOT = Path(__file__).resolve().parents[1]
PLUGIN = ROOT / 'plugins/native/RevenueCat'
FACADE = ROOT / 'lua/revenuecat.lua'
DOCS = ROOT / 'docs'
FIXTURES = ROOT / 'tests/fixtures'
UNITY = DOCS / 'unity-11.4.0.json'
NATIVE = DOCS / 'native-apis.json'
PROBLEMS = []


def read(file):
    return file.read_text(encoding='utf-8')


def data(file):
    return json.loads(read(file))


def check(ok, message):
    if not ok:
        PROBLEMS.append(message)


def verify(file, expected, write):
    if write:
        file.write_text(expected, encoding='utf-8')
    else:
        check(file.exists() and read(file) == expected, f'{file.name} is stale, run tools/check.py --write')


def unity_snapshot(source):
    source = source.resolve()
    file = source / 'Purchases.cs'
    config = source / 'PurchasesConfiguration.cs'

    def extract(path, pattern):
        text = read(path).replace('\r\n', '\n')
        hits = {}
        for match in re.finditer(pattern, text, re.M):
            hits.setdefault(match[1], []).append(text.count('\n', 0, match.start()) + 1)
        return {'sha256': hashlib.sha256(text.encode()).hexdigest(), 'declarations': dict(sorted(hits.items()))}

    return {
        'tag': '11.4.0',
        file.name: extract(file, r'^    public (?:static )?(?!delegate)\w+\?? (\w+)\('),
        config.name: extract(config, r'^            public Builder (Set\w+)\(')
    }


def lua_groups(source):
    groups = {}
    seen = set()
    for name in ('shared', 'android', 'ios'):
        block = re.search(r'local ' + name + r' = \[\[(.*?)\]\]', source, re.S)[1]
        groups[name] = block.split()
        for method in groups[name]:
            check(method not in seen, 'Duplicate method ' + method)
            seen.add(method)
    return groups


def native(platform):
    if platform == 'android':
        ext = 'kt'
        branch = r'^\s*((?:"[a-z]\w*"\s*,\s*)*"[a-z]\w*")\s*->'
    else:
        ext = 'swift'
        branch = r'^\s*case\s+((?:"[a-z]\w*"\s*,\s*)*"[a-z]\w*")\s*:'
    path = PLUGIN / platform / ('JasperRevenueCat.' + ext)
    source = read(path)
    actions, events = {}, {}
    for match in re.finditer(branch, source, re.M):
        for method in re.finditer(r'"(\w+)"', match[1]):
            offset = match.start(1) + method.start()
            actions.setdefault(method[1], (path, source.count('\n', 0, offset) + 1))
    for file in sorted(path.parent.glob('*.' + ext)):
        content = read(file)
        for match in re.finditer(r'(?:\bemit|jasperRCEmit|\bcustomRequest)\("([a-z]\w+)"', content):
            events.setdefault(match[1], (file, content.count('\n', 0, match.start()) + 1))
    return actions, events


def evidence(ref, label='código'):
    if ref is None:
        return '—'
    file, line = ref
    return f'[{label}](../{file.relative_to(ROOT).as_posix()}#L{line})'


def tests(platform):
    coverage = {}
    files = [FIXTURES / 'cases.json', FIXTURES / (platform + '.json'), FIXTURES / 'release.json']
    if platform == 'ios':
        files.append(FIXTURES / 'ios-release.json')
    for file in files:
        lines = read(file).splitlines()
        matched = [n for n, line in enumerate(lines, 1) if re.match(r'\s*\["\w+",', line)]
        cases = data(file)
        check(len(matched) == len(cases), 'Unexpected fixture format in ' + file.name)
        for step, number in zip(cases, matched):
            method = step[0]
            error = step[3] if len(step) >= 4 else None
            label = 'error' if error else 'éxito'
            if error == 'unsupported':
                label = 'sin soporte'
            if file.name.endswith('release.json'):
                label = 'Release'
            if len(step) > 5 and step[5] == 'cancelOwner':
                label = 'evento tras cancelación'
            coverage.setdefault(method, {}).setdefault(label, (file, number))
    return coverage


def test_link(items, method):
    return ' '.join(evidence(ref, name) for name, ref in sorted(items.get(method, {}).items())) or '—'


def game_tests(methods):
    """Direct Lua call sites in the exported game, independent of the native case counts."""
    links = {}
    scene = ROOT / 'tests/game/Smoke.lua'
    for number, line in enumerate(read(scene).splitlines(), 1):
        for operation, name in re.findall(r'\binvoke\("(\w+)"|\brc\.(\w+)\(', line):
            method = operation or name
            if method in methods:
                links.setdefault(method, (scene, number))
    for name in ('presentCheckpoint', 'completeCheckpointPaywall', 'resolveCheckpointError', 'detachCheckpoint'):
        check(name in links, 'Missing game test for ' + name)
    return links


def storekit_tests(methods):
    source = ROOT / 'tests/ios/StoreKitTests.m'
    links = {}
    for number, line in enumerate(read(source).splitlines(), 1):
        for name in re.findall(r'\[self (?:call|buy):@"(\w+)"', line):
            check(name in methods, 'Unknown StoreKit test operation ' + name)
            links.setdefault(name, (source, number))
    for name in ('purchasePackage', 'purchaseProduct', 'restorePurchases', 'getCurrentOfferingForPlacement'):
        check(name in links, 'Missing StoreKit test for ' + name)
    return links


UNITY_ALIASES = {
    'Setup': ('configure', 'Alias anterior'),
    'IsConfigured': ('isConfigured', 'Función síncrona de Lua'),
    'SetDebugLogsEnabled': ('setLogLevel', 'Elige `DEBUG` o `INFO`'),
    'OverridePreferredUILocale': ('overridePreferredLocale', 'Usa `locale`'),
    'SyncObserverModeAmazonPurchase': ('syncAmazonPurchase', 'Alias anterior, solo Amazon'),
    'ParseAsWebPurchaseRedemption': ('isWebPurchaseRedemptionURL', 'Pasa la misma URL a `redeemWebPurchase`'),
    'PurchaseDiscountedProduct': ('purchaseProduct', 'Apple `signedDiscountHandle`'),
    'PurchaseDiscountedPackage': ('purchasePackage', 'Apple `signedDiscountHandle`'),
    'PurchasePackageWithWinBackOffer': ('purchasePackage', 'Apple `winBackOfferID`'),
    'PurchaseProductWithWinBackOffer': ('purchaseProduct', 'Apple `winBackOfferID`'),
    'GetEligibleWinBackOffersForPackage': ('getEligibleWinBackOffers', 'Usa `packageParams`'),
    'GetEligibleWinBackOffersForProduct': ('getEligibleWinBackOffers', 'Usa `productIdentifier`'),
    'AddAttributionData': ('setAttributes', 'Método obsoleto y vacío de Unity. Usa los setters de cada proveedor.')
}

BUILDER = {
    'SetAppUserId': 'appUserID',
    'SetPurchasesAreCompletedBy': 'purchasesAreCompletedBy + storeKitVersion',
    'SetUseAmazon': 'store = "AMAZON"',
    'SetDangerousSettings': 'autoSyncPurchases',
    'SetEntitlementVerificationMode': 'verificationMode',
    'SetAutomaticDeviceIdentifierCollectionEnabled': 'deviceIdentifierCollectionMode',
    'SetPreferredUILocaleOverride': 'preferredLocale'
}


def matrix(groups, routes, events, upstream):
    methods = sum(groups.values(), [])
    android, ios = tests('android'), tests('ios')
    game = game_tests(methods)
    kit = storekit_tests(routes['ios'])
    overview = []
    for platform, cases in (('android', android), ('ios', ios)):
        names = set(routes[platform])
        covered = names.intersection(cases)
        successes = {name for name in covered if 'éxito' in cases[name]}
        check(not set(cases) - set(methods) - {'getEligibleX'}, 'Unknown operation in ' + platform + ' tests')
        label = 'Android' if platform == 'android' else 'iOS'
        overview.append(f'| {label} | {len(names)} | {len(successes)} | {len(covered - successes)} | '
                        f'{len(names - covered)} |')
    lines = [
        '# Cobertura por operación', '',
        'Generada con `python3 tools/check.py --write`. Consulta las [pruebas](TESTING.md), '
        '[limitaciones](LIMITS.md) y el [inventario de SDK nativos y UI de Unity](NATIVE.md).', '',
        f'{len(methods)} operaciones asíncronas. Hay {len(groups["shared"])} comunes, '
        f'{len(groups["android"])} exclusivas de Android y {len(groups["ios"])} exclusivas de iOS. '
        'Cada enlace a código identifica una rama nativa. Los enlaces de prueba señalan una llamada y su '
        'resultado esperado en el host aislado. Un guion en una columna de prueba indica que no hay '
        'caso directo. Los casos «sin soporte» verifican un rechazo según la plataforma, versión u opción. '
        'La prueba de cancelación verifica el evento global al retirar el receptor del callback. '
        'Se aplican los requisitos de dispositivo, tienda y cuenta.', '',
        '## Operaciones incluidas en las pruebas nativas', '',
        'Cada operación de la plataforma se cuenta una vez. Un éxito significa que el puente completó la '
        'llamada sin error en la aplicación aislada. Puede ser una respuesta vacía, un booleano falso o el '
        'envío de un evento con el seguimiento desactivado. Los casos con rechazo esperado se cuentan '
        'aparte si no hay caso de éxito. Consulta [los resultados y su alcance](TESTING.md#resultados-de-la-verificación).', '',
        '| Plataforma | Implementadas | Con caso de éxito | Solo rechazo | Sin caso directo |',
        '| --- | --- | --- | --- | --- |', *overview, '',
        '## Referencia por operación', '',
        'Juego enlaza la primera llamada explícita de la escena Lua exportada. StoreKit enlaza la '
        '[prueba local de Apple](TESTING.md#storekit-local-con-xctest). Ambas columnas incluyen ejercicios '
        'de error y de éxito y se mantienen al margen del recuento de los casos JSON.', '',
        '| Operación Lua | Android | iOS | Prueba Android | Prueba iOS | Juego | StoreKit |',
        '| --- | --- | --- | --- | --- | --- | --- |'
    ]
    for method in sorted(methods):
        lines.append(f'| `{method}` | {evidence(routes["android"].get(method))} | '
                     f'{evidence(routes["ios"].get(method))} | {test_link(android, method)} | {test_link(ios, method)} | '
                     f'{evidence(game.get(method), "Lua")} | {evidence(kit.get(method), "XCTest")} |')
    names = sorted(set(events['android']) | set(events['ios']))
    lines.extend(['', f'## {len(names)} eventos', '', '| Evento | Emisor Android | Emisor iOS |',
                  '| --- | --- | --- |'])
    for name in names:
        lines.append(f'| `{name}` | {evidence(events["android"].get(name))} | {evidence(events["ios"].get(name))} |')
    methods_by_lower = {m.lower(): m for m in methods}
    declarations = upstream['Purchases.cs']['declarations']
    url = 'https://github.com/RevenueCat/purchases-unity/blob/11.4.0/RevenueCat/Scripts/'
    lines.extend(['', '## Migración desde Unity', '',
                  f'Comparación con {len(declarations)} nombres de métodos públicos distintos de `Purchases.cs` '
                  f'({sum(map(len, declarations.values()))} declaraciones con sobrecargas). '
                  'La tabla cubre la clase Purchases. Consulta la descripción de eventos, modelos, vistas y '
                  'callbacks en la [referencia de la API](API.md).', '',
                  '| Método de Unity | Lua de JasperEngine | Notas |', '| --- | --- | --- |'])
    for name, refs in declarations.items():
        default = (methods_by_lower.get(name.lower()), '')
        target, note = UNITY_ALIASES.get(name, default)
        check(target in methods or target == 'isConfigured', 'Unmapped Unity method ' + name)
        lines.append(f'| [{name}]({url}Purchases.cs#L{refs[0]}) | `{target}` | {note} |')
    lines.extend(['', '## Configuración de Unity', '',
                  'Indica la clave pública en `apiKey`. Pasa las opciones directamente a `configure`.', '',
                  '| Método de Builder | Opción Lua |', '| --- | --- |'])
    sources = read(FACADE) + ''.join(read(p) for p in PLUGIN.rglob('JasperRevenueCat.*'))
    for name, refs in upstream['PurchasesConfiguration.cs']['declarations'].items():
        option = BUILDER.get(name, name[3].lower() + name[4:])
        check(option.split()[0] in sources, 'Unmapped Unity configuration ' + name)
        lines.append(f'| [{name}]({url}PurchasesConfiguration.cs#L{refs[0]}) | `{option}` |')
    return '\n'.join(lines) + '\n'


def typed_facade(source, groups, events):
    source = re.sub(r'---@alias RCEvent\n(?:---\| "[^"]+"\n)+\n', '', source)
    event_names = sorted(set(events['android']) | set(events['ios']))
    aliases = '---@alias RCEvent\n' + ''.join(f'---| "{name}"\n' for name in event_names)
    source = source.replace('---RevenueCat for JasperEngine.', aliases + '\n---RevenueCat for JasperEngine.')
    source = re.sub(r'(---@class JasperRevenueCat\n)(?:---@field [^\n]+\n)*', r'\1', source)
    hints = []
    specific = {
        'configure': 'RCConfiguration', 'getCustomerInfo': 'RCCustomerQuery', 'logIn': '{appUserID:string}',
        'getProducts': 'RCProductQuery', 'getCurrentOfferingForPlacement': 'RCPlacementQuery',
        'purchasePackage': 'RCPackagePurchase', 'purchaseProduct': 'RCProductPurchase',
        'purchaseSubscriptionOption': 'RCOptionPurchase', 'presentPaywall': 'RCPaywall',
        'presentPaywallIfNeeded': 'RCConditionalPaywall', 'showPaywallView': 'RCEmbeddedPaywall',
        'logInWithIdentity': '{identity:RCIdentity}', 'setLogLevel': '{level:RCLogLevel}',
        'canMakePayments': '{features?:integer[]}', 'setProxyURL': '{url?:string}',
        'checkTrialOrIntroductoryPriceEligibility': '{productIdentifiers:string[]}',
        'presentCustomerCenter': '{displayCloseButton?:boolean}',
        'showCustomerCenterView': '{frame?:RCFrame, displayCloseButton?:boolean}', 'setViewFrame': '{frame:RCFrame}',
        'resolvePaywallRequest': '{requestId:string, result:"SUCCESS"|"ERROR"|"CANCELLATION", errorMessage?:string}',
        'resolvePaywallApproval': 'RCDecision', 'completePromotedPurchase': 'RCDecision',
        'presentCheckpoint': 'RCCheckpoint',
        'completeCheckpointPaywall': '{requestId:string, result:"CONTINUED"|"CLOSED"|"NAVIGATED_BACK"}',
        'resolveCheckpointError': '{requestId:string, outcome?:RCCheckpointOutcome}',
        'detachCheckpoint': '{callId:string, activePaywallRequestId?:string}',
        'presentPaywallPreview': 'RCURL', 'isWebPurchaseRedemptionURL': 'RCURL', 'redeemWebPurchase': 'RCURL',
        'showInAppMessages': '{types?:RCMessageType[]}',
        'trackCustomPaywallImpression': '{paywallId?:string, offeringId?:string, presentedOfferingContext?:RCOfferingContext}|RCPresented',
        'spendVirtualCurrencies': '{amounts:table<string,integer>, reference?:string}',
        'overridePreferredLocale': '{locale?:string}', 'setPurchasesAreCompletedBy': '{value:"REVENUECAT"|"MY_APP"}',
        'setAttributes': '{attributes:table<string,any>}',
        'setAppsFlyerConversionData': '{data:table}', 'setAppstackAttributionParams': '{data:table}',
        'trackAdDisplayed': '{data:RCAdImpression}', 'trackAdOpened': '{data:RCAdImpression}',
        'trackAdRevenue': '{data:RCAdRevenue}', 'trackAdLoaded': '{data:RCAdImpression}',
        'trackAdFailedToLoad': '{data:RCAdFailure}', 'trackAdRewardEarnedUnverified': '{data:RCAdImpression}',
        'trackRewardedAdPromptShown': '{data:RCAdPrompt}', 'trackRewardedAdPromptAccepted': '{data:RCAdPrompt}',
        'getAdRewards': '{adUnitId:string}', 'generateRewardVerificationToken': '{impressionId:string}',
        'pollRewardVerification': '{clientTransactionId:string, trackingMetadata?:table}',
        'syncAmazonPurchase': 'RCAmazonSync', 'getPromotionalOffer': 'RCDiscountQuery',
        'getEligiblePromotionalOffers': 'RCOfferQuery', 'getEligibleWinBackOffers': 'RCOfferQuery',
        'getMultiSeatInfo': 'RCOfferQuery', 'presentMultiSeatInvitationSheet': 'RCOfferQuery',
        'beginRefundRequestForProduct': '{productIdentifier:string}',
        'beginRefundRequestForEntitlement': '{entitlementIdentifier:string}',
        'recordPurchase': '{productIdentifier:string}'
    }
    for name in ('setLogHandler', 'setAuthenticationListener', 'setAdTrackingEnabled', 'setTrackedEvents',
                 'setAllowSharingStoreAccount', 'setDebugEvents', 'setSimulatesAskToBuyInSandbox', 'setVerboseLogs'):
        specific[name] = 'RCSwitch'
    # Attribute setters share set(value) / clear. Get their names from the Android dispatch.
    for name in re.findall(r'"(set\w+)" -> [^\n]*?attribute\(p\)', read(PLUGIN / 'android/JasperRevenueCat.kt')):
        specific[name] = 'RCAttribute'
    callbacks = {
        'configure': 'RCStateCallback', 'getState': 'RCStateCallback',
        'getSDKHealthReport': 'RCHealthCallback', 'checkSDKHealth': 'RCBooleanCallback',
        'getCustomerInfo': 'RCCustomerCallback', 'logOut': 'RCCustomerCallback',
        'restorePurchases': 'RCCustomerCallback', 'syncPurchases': 'RCCustomerCallback',
        'logIn': 'RCLoginCallback', 'getProducts': 'RCProductsCallback',
        'getCurrentOfferingForPlacement': 'RCOfferingCallback',
        'getOfferings': 'RCOfferingsCallback', 'getCachedOfferings': 'RCOfferingsCallback',
        'syncAttributesAndOfferingsIfNeeded': 'RCOfferingsCallback',
        'purchasePackage': 'RCPurchaseCallback', 'purchaseProduct': 'RCPurchaseCallback',
        'purchaseSubscriptionOption': 'RCPurchaseCallback',
        'presentPaywall': 'RCPaywallCallback', 'presentPaywallIfNeeded': 'RCPaywallCallback',
        'getAppUserID': 'RCStringCallback', 'getCurrentAccessToken': 'RCStringCallback',
        'getStorefrontLocale': 'RCStringCallback', 'getProxyURL': 'RCStringCallback',
        'isAnonymous': 'RCBooleanCallback', 'isSandbox': 'RCBooleanCallback', 'canMakePayments': 'RCBooleanCallback',
        'isWebPurchaseRedemptionURL': 'RCBooleanCallback', 'presentPaywallPreview': 'RCBooleanCallback',
        'getAmazonLWAConsentStatus': 'RCBooleanCallback', 'dismissView': 'RCBooleanCallback',
        'detachCheckpoint': 'RCBooleanCallback', 'presentCheckpoint': 'RCCheckpointCallback',
        'getVirtualCurrencies': 'RCCurrencyCallback', 'getCachedVirtualCurrencies': 'RCCurrencyCallback',
        'getPromotionalOffer': 'RCOfferCallback', 'getEligiblePromotionalOffers': 'RCOfferListCallback',
        'logInWithIdentity': 'RCCustomerCallback', 'setAppstackAttributionParams': 'RCOfferingsCallback'
    }
    optional = {'getCustomerInfo', 'presentPaywall', 'showPaywallView', 'showInAppMessages',
                'showCustomerCenterView', 'presentCustomerCenter', 'canMakePayments', 'setProxyURL',
                'overridePreferredLocale', 'trackCustomPaywallImpression'}
    check(not (set(specific) | set(callbacks)) - set(sum(groups.values(), [])), 'Unknown operation in type hints')
    for platform, methods in groups.items():
        for name in methods:
            suffix = '' if platform == 'shared' else ' # ' + ('iOS' if platform == 'ios' else 'Android') + ' only'
            signature = 'RevenueCatOperation'
            if name in specific or name in callbacks:
                params = specific.get(name, 'table')
                result = callbacks.get(name, 'RevenueCatCallback')
                if name in optional or name not in specific:
                    signature = f'fun(params?:{params}|{result}, callback?:{result}|NativeCallOptions, options?:NativeCallOptions):NativeCall?'
                else:
                    signature = f'fun(params:{params}, callback?:{result}, options?:NativeCallOptions):NativeCall?'
            hints.append('---@field ' + name + ' ' + signature + suffix)
    key = '---@class JasperRevenueCat\n'
    return source.replace(key, key + '\n'.join(hints) + '\n')


def check_versions(source):
    settings = data(ROOT / 'settings.json')
    spec = read(PLUGIN / 'plugin.yaml')
    version = re.search(r'local rc = \{ version = "([\d.]+)"', source)[1]
    check('version: ' + version + '\n' in spec, 'Plugin version mismatch')
    for file in PLUGIN.rglob('JasperRevenueCat.*'):
        check(f'= "{version}"' in read(file), 'Version mismatch in ' + file.name)
    swift, = settings['ios.swift_packages']
    for value in [swift['url'], swift['version'], *swift['products'], *settings['android.gradle_dependencies']]:
        check(spec.count(value) > 0, 'Missing dependency in plugin.yaml ' + value)
    check(spec.count('com.revenuecat.purchases:') == 2, 'Check Android dependency list')


def check_resolved_versions(*, swift=None, android=None, galaxy=False):
    """Compare actual build resolutions with the native API inventory, without running a package manager."""
    hybrid = data(ROOT / 'settings.json')['ios.swift_packages'][0]['version']
    if swift is not None:
        pins = {}
        for pin in swift['pins']:
            identity = pin['identity']
            if identity in ('purchases-hybrid-common', 'purchases-ios-spm'):
                pins.setdefault(identity, []).append(pin['state'].get('version'))
        for identity, tag in [('purchases-hybrid-common', hybrid), ('purchases-ios-spm', surface.SOURCES['ios'][1])]:
            check(pins.get(identity) == [tag], f'SwiftPM expected {identity} {tag}, got {pins.get(identity)}')
    if android is not None:
        expected = {'purchases', 'purchases-ui', 'purchases-store-amazon',
                    'purchases-hybrid-common', 'purchases-hybrid-common-ui'}
        versions = {}
        for block in re.findall(r'\bmaven_library\s*\{([^{}]*)\}', android):
            fields = dict(re.findall(r'(groupId|artifactId|version):\s*"([^"]+)"', block))
            if fields.get('groupId') == 'com.revenuecat.purchases':
                versions.setdefault(fields.get('artifactId'), set()).add(fields.get('version'))
        # A partial Galaxy integration is also an error, even when --galaxy was omitted.
        adapters = {'purchases-store-galaxy', 'purchases-hybrid-common-store-galaxy'}
        if galaxy or adapters.intersection(versions):
            expected.update(adapters)
        for artifact in sorted(expected):
            tag = hybrid if artifact.startswith('purchases-hybrid-common') else surface.SOURCES['android'][1]
            check(versions.get(artifact) == {tag}, f'Gradle expected {artifact} {tag}, got {versions.get(artifact)}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true', help='update generated files')
    parser.add_argument('--ios-resolved', type=Path, help='check the exported game’s SwiftPM Package.resolved')
    parser.add_argument('--android-report', type=Path, help='check the exported game’s AGP sdkDependencies.txt')
    parser.add_argument('--galaxy', action='store_true', help='require Galaxy modules in --android-report')
    parser.add_argument('--unity-scripts', type=Path, help='path to the upstream RevenueCat/Scripts at tag 11.4.0')
    for kind in surface.SOURCES:
        parser.add_argument('--' + kind + '-source', type=Path, help='upstream release root for ' + kind)
    args = parser.parse_args()
    if args.galaxy and not args.android_report:
        parser.error('--galaxy requires --android-report')
    if args.ios_resolved or args.android_report:
        try:
            check_resolved_versions(swift=data(args.ios_resolved) if args.ios_resolved else None,
                                    android=read(args.android_report) if args.android_report else None,
                                    galaxy=args.galaxy)
        except (OSError, KeyError, AttributeError, TypeError, ValueError) as error:
            parser.error(f'Cannot read dependency report: {error}')
    if args.unity_scripts:
        verify(UNITY, json.dumps(unity_snapshot(args.unity_scripts), indent=2) + '\n', args.write)
    source = read(FACADE)
    groups = lua_groups(source)
    check_versions(source)
    routes, events = {}, {}
    for platform in ('android', 'ios'):
        routes[platform], events[platform] = native(platform)
        expected = set(groups['shared'] + groups[platform])
        actual = set(routes[platform])
        check(expected == actual, f'{platform}: missing {expected-actual}, extra {actual-expected}')
    verify(FACADE, typed_facade(source, groups, events), args.write)
    verify(DOCS / 'COVERAGE.md', matrix(groups, routes, events, data(UNITY)), args.write)
    index = data(NATIVE)
    for kind in surface.SOURCES:
        root = getattr(args, kind + '_source')
        if root:
            index[kind] = surface.snapshot(kind, root)
    verify(NATIVE, surface.encoded(index), args.write)
    verify(DOCS / 'NATIVE.md', surface.inventory(index, groups, events, source, check), args.write)
    names = set(sum(groups.values(), [])) | set(events['android']) | set(events['ios'])
    if (DOCS / 'API.md').exists():
        reference = read(DOCS / 'API.md')
        missing = [n for n in sorted(names) if not re.search(r'\b' + n + r'\b', reference)]
        check(not missing, 'Missing from docs/API.md ' + ', '.join(missing))
        event_table = reference.split('## Eventos disponibles')[-1].split('## Errores')[0]
        documented = set(re.findall(r'`([a-z]\w+)`', '\n'.join(
            row.split('|')[1] for row in event_table.splitlines() if row.startswith('| `'))))
        emitted = set(events['android']) | set(events['ios'])
        check(emitted == documented, f'Events, missing docs {emitted-documented}, no emitter {documented-emitted}')
    else:
        check(False, 'Missing docs/API.md')
    for file in [ROOT / 'README.md', ROOT / 'INTEGRATION.md', ROOT / 'examples/README.md', *DOCS.glob('*.md')]:
        for link in re.findall(r'\]\(([^)#]+)', read(file)):
            if not link.startswith(('https://', 'http://')):
                check((file.parent / link).exists(), f'Broken local link {link} in {file.name}')
    if PROBLEMS:
        sys.exit('\n'.join(PROBLEMS))
    if args.ios_resolved:
        print('PASS SwiftPM RevenueCat versions in Package.resolved')
    if args.android_report:
        print('PASS Gradle RevenueCat versions in sdkDependencies.txt')
    print('PASS', len(sum(groups.values(), [])), 'operations,', len(set(events['android']) | set(events['ios'])),
          'events, plugin versions, native and Unity mapping, API names, Lua hints and coverage')


if __name__ == '__main__':
    main()
