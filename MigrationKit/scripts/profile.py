import json
import re
from pathlib import Path
from urllib.parse import urlsplit

ROUTES = {
    'open': '/client/face-verification/open',
    'userStatus': '/client/face-verification/user-status',
    'session': '/client/face-verification/session',
    'result': '/client/face-verification/result',
    'decline': '/client/face-verification/decline',
}

BINDINGS = {
    'thoracicStretchingRampFerny.pelageTyrosineBranch': ('registration.baseURL', 'url'),
    'thoracicStretchingRampFerny.komondorPreeningNeoprene': ('registration.appID', 'string'),
    'ragdollAspartateBeet.dewclawCaressSnowy': ('business.baseURL', 'url'),
    'peltComposureCanopy.coonPopcorningZeoliteHydrophyte': ('business.readyPath', 'string'),
    'peltComposureCanopy.dentitionEnduranceAquascape': ('business.verifyPath', 'string'),
    'peltComposureCanopy.turtleLamellaCambial': ('business.method', 'string'),
    'peltComposureCanopy.bengalDiurnalSilken': ('business.timeoutSeconds', 'number'),
    'peltComposureCanopy.cockatooTimingAquariumShears.furCatabolicStroller': ('business.requestFields.deviceID', 'string'),
    'peltComposureCanopy.cockatooTimingAquariumShears.napeEccentricBiofilm': ('business.requestFields.appVersion', 'string'),
    'peltComposureCanopy.cockatooTimingAquariumShears.canineHygrometryMagenta': ('business.requestFields.pushToken', 'string'),
    'peltComposureCanopy.cockatooTimingAquariumShears.forelimbHoardTwigHumectant': ('business.requestFields.ready', 'string'),
    'peltComposureCanopy.cockatooTimingAquariumShears.terrapinMasticationClasp': ('business.readyValue', 'number'),
    'peltComposureCanopy.cockatooTimingAquariumShears.dormouseBrothXerophyte': ('business.requestFields.transactionID', 'string'),
    'peltComposureCanopy.cockatooTimingAquariumShears.hamsterEquanimityContrast': ('business.requestFields.receipt', 'string'),
    'peltComposureCanopy.cockatooTimingAquariumShears.axolotlCrumbleLusterParsnip': ('business.requestFields.orderID', 'string'),
    'beauceronElectrolyteStolon.devonMorselGleamPond': ('business.receive.payload', 'string'),
    'beauceronElectrolyteStolon.smokeCognitionSunlit': ('business.receive.actionField', 'string'),
    'beauceronElectrolyteStolon.caudalComfortNettle': ('business.receive.purchaseAction', 'string'),
    'beauceronElectrolyteStolon.vizslaSanitationCanvas': ('business.receive.logoutAction', 'string'),
    'beauceronElectrolyteStolon.pixiebobMarkerRoost': ('business.receive.externalAction', 'string'),
    'beauceronElectrolyteStolon.fleeceSeasonalCottonLucent': ('business.receive.forwardAction', 'string'),
    'beauceronElectrolyteStolon.ribLipaseHemp': ('business.receive.closeAction', 'string'),
    'beauceronElectrolyteStolon.retrieverForagingToothpaste': ('business.receive.productID', 'string'),
    'beauceronElectrolyteStolon.vibrissaeLocomotionMoonlit': ('business.receive.orderID', 'string'),
    'beauceronElectrolyteStolon.dewlapTryptophanAmberDuvet': ('business.receive.url', 'string'),
    'koiForageKamut.chickenOsmolarityRoot': ('business.callback.actionField', 'string'),
    'koiForageKamut.auricleRuminationOregano': ('business.callback.purchaseAction', 'string'),
    'koiForageKamut.quillMagnesiumHingeDichromatic': ('business.callback.orderID', 'string'),
    'koiForageKamut.eurasierZeaxanthinEmerald': ('business.callback.productID', 'string'),
    'koiForageKamut.neckResilienceCumin': ('business.callback.success', 'string'),
    'koiForageKamut.urodeleTrabeculaSnowflake': ('business.callback.status', 'string'),
    'koiForageKamut.clawFermentSpelt': ('business.callback.message', 'string'),
    'koiForageKamut.ochreSudsMesh': ('business.callback.reason', 'string'),
    'koiForageKamut.pupEnrichmentGleam': ('business.callback.stateEvent', 'string'),
    'koiForageKamut.kestrelSeleniumEnclosureBolster': ('business.callback.state', 'string'),
    'koiForageKamut.dragonZincRug': ('business.callback.source', 'string'),
    'koiForageKamut.viscachaOlfactoryLettuce': ('business.callback.sourceValue', 'string'),
    'pharynxPaceSapling.corydorasEnduranceSlateOrchardgrass': ('business.externalSchemes', 'array'),
    'peltCarotenePlantain.caudateToneDew': ('persistence.purchaseRecordsKey', 'string'),
    'peltCarotenePlantain.cockatooAccuracyTapioca': ('persistence.pushTokenKey', 'string'),
    'peltCarotenePlantain.harrierCriteriaPanicleBreeze': ('persistence.keychainFallbackBundleID', 'string'),
    'peltCarotenePlantain.coonhoundSootheDandelion': ('persistence.keychainLegacyFallbackBundleID', 'string'),
    'peltCarotenePlantain.napeIronPhosphorescence': ('persistence.legacyServiceSuffix', 'string'),
    'peltCarotenePlantain.akitaRejuvenationAgile': ('persistence.deviceAccountSuffix', 'string'),
    'peltCarotenePlantain.corgiSulfurHarnessAutumnal': ('persistence.legacyDeviceAccountSuffix', 'string'),
    'peltCarotenePlantain.devonBrumationFrost': ('persistence.generatedDeviceSuffix', 'string'),
    'loryReticulumClover.plecoCuriositySchist': ('assets.fallbackBackgroundName', 'string'),
    'loryReticulumClover.beauceronPateDillCoir': ('assets.launchImageName', 'string'),
    'loryReticulumClover.mastiffFlockingDiatomite': ('persistence.purchaseNotificationName', 'string'),
    'loryReticulumClover.tortoiseshellStaminaEscarole': ('assets.fallbackDarkCSSVariable', 'string'),
    'loryReticulumClover.lynxEversionHull': ('assets.fallbackLightCSSVariable', 'string'),
}


def at(profile, dotted):
    value = profile
    for key in dotted.split('.'):
        if not isinstance(value, dict) or key not in value:
            raise ValueError('Missing configuration: ' + dotted)
        value = value[key]
    return value


def string(value, name, optional=False):
    if not isinstance(value, str) or (not optional and not value.strip()):
        raise ValueError('Fill configuration: ' + name)
    if any(ord(c) < 32 for c in value) or value != value.strip():
        raise ValueError('Invalid whitespace/control character: ' + name)
    return value


def path(value, name):
    string(value, name)
    if value.startswith('/') or '\\' in value or any(p in ('', '.', '..') for p in value.split('/')):
        raise ValueError('Expected safe relative path: ' + name)
    return value


def validate(profile, pack=False):
    if profile.get('schemaVersion') != 1:
        raise ValueError('Unsupported schemaVersion')
    if profile.get('referenceOnly'):
        raise ValueError('This is a Yalovy reference; use project.template.json for a new app')
    for _, (name, kind) in BINDINGS.items():
        value = at(profile, name)
        if kind in ('url', 'string'):
            string(value, name)
        elif kind == 'number':
            if type(value) not in (int, float) or not (-1e9 < value < 1e9):
                raise ValueError('Expected finite number: ' + name)
        elif kind == 'array':
            if not isinstance(value, list) or not value or len(set(value)) != len(value):
                raise ValueError('Expected unique nonempty array: ' + name)
            for item in value:
                string(item, name)
    for name in ('registration.baseURL', 'business.baseURL'):
        url = urlsplit(at(profile, name))
        if url.scheme != 'https' or not url.hostname or url.port not in (None, 443) or url.username or url.password or url.path not in ('', '/') or url.query or url.fragment or re.search(r'[\s\\]', at(profile, name)):
            raise ValueError('Expected HTTPS origin: ' + name)
    if at(profile, 'registration.paths') != ROUTES:
        raise ValueError('This adapter requires the supplied v2 routes; new API protocols need a reviewed adapter')
    for name in ('business.readyPath', 'business.verifyPath'):
        value = at(profile, name)
        if not value.startswith('/') or value.startswith('//') or re.search(r'[\s\\?#]', value) or any(p in ('.', '..') for p in value.split('/')):
            raise ValueError('Invalid endpoint path: ' + name)
    if at(profile, 'business.method') != 'POST' or not 0 < at(profile, 'business.timeoutSeconds') <= 120:
        raise ValueError('Keep the reviewed POST request method and a bounded timeout')
    if at(profile, 'business.verificationSuccessContract') != 'empty-json-object':
        raise ValueError('A different verification envelope needs an explicit parser adapter')
    for key in ('receive', 'requestFields', 'callback'):
        values = list(at(profile, 'business.' + key).values())
        if len(values) != len(set(values)):
            raise ValueError('Ambiguous business wire fields/actions in ' + key)
    if not set(at(profile, 'business.externalSchemes')).issubset({'https', 'http', 'itms-apps'}):
        raise ValueError('A new external scheme needs a navigation-policy review')
    if profile.get('migration', {}).get('targetIntegrationDirectory') != 'yalovyui':
        raise ValueError('Generated integration sources belong in the target yalovyui folder')
    for key in ('archiveName', 'cacheDirectory', 'aArchiveName', 'aCacheDirectory', 'aEntryFile'):
        path(at(profile, 'resources.' + key), 'resources.' + key)
    for key in ('archiveName', 'aArchiveName'):
        if '/' in at(profile, 'resources.' + key) or at(profile, 'resources.' + key).endswith('.png'):
            raise ValueError('Use a single resource name without .png: resources.' + key)
    cache = Path(at(profile, 'resources.cacheDirectory'))
    a_cache = Path(at(profile, 'resources.aCacheDirectory'))
    if cache == a_cache or cache in a_cache.parents or a_cache in cache.parents:
        raise ValueError('A and registration cache directories must be separate')
    if at(profile, 'resources.archiveName') == at(profile, 'resources.aArchiveName'):
        raise ValueError('A and registration archive names must be distinct')
    required = at(profile, 'resources.aRequiredFiles')
    if not isinstance(required, list) or not required:
        raise ValueError('Fill resources.aRequiredFiles')
    for item in required:
        path(item, 'resources.aRequiredFiles')
    if at(profile, 'resources.aEntryFile') not in required:
        raise ValueError('aEntryFile must be included in aRequiredFiles')
    path(at(profile, 'persistence.purchasesDirectory'), 'persistence.purchasesDirectory')
    order_key = at(profile, 'persistence.purchaseRecordsKey')
    if not re.fullmatch(r'[A-Za-z0-9_.-]+', order_key) or order_key in ('.', '..'):
        raise ValueError('purchaseRecordsKey must be one safe filename component')
    key = at(profile, 'resources.archiveKeyHex')
    if (pack or key) and not re.fullmatch(r'[0-9a-fA-F]{64}', key):
        raise ValueError('Provide the matching resource archive AES key as 64 hexadecimal characters')
    if at(profile, 'aSession.adapterKind') not in ('pinia-webview', 'custom'):
        raise ValueError('Choose pinia-webview or custom for aSession.adapterKind')
    for key in ('name', 'primary', 'background', 'text', 'accent', 'loadingAccent', 'secondaryAccent'):
        value = string(at(profile, 'brand.' + key), 'brand.' + key)
        if key != 'name' and not re.fullmatch(r'#[0-9A-Fa-f]{6}', value):
            raise ValueError('Use a six-digit hex color: brand.' + key)
    for key in ('background', 'text'):
        if not re.fullmatch(r'#[0-9A-Fa-f]{6}', at(profile, 'business.' + key)):
            raise ValueError('Use a six-digit hex color: business.' + key)
    for key in ('accountStorageKey', 'homePath', 'appRootID', 'piniaStoreID', 'defaultDisplayName', 'anonymousUsernamePrefix', 'defaultAvatarURL'):
        string(at(profile, 'aSession.' + key), 'aSession.' + key)
    string(at(profile, 'aSession.seedAccountEmail'), 'aSession.seedAccountEmail', optional=True)
    for key in ('registeredInitialTokens', 'anonymousInitialTokens'):
        if type(at(profile, 'aSession.' + key)) is not int or at(profile, 'aSession.' + key) < 0:
            raise ValueError('Expected nonnegative integer: aSession.' + key)
    return profile


def swift_string(value):
    result = '"'
    for character in value:
        code = ord(character)
        if character == '\\':
            result += '\\\\'
        elif character == '"':
            result += '\\"'
        elif code < 32 or code == 127:
            result += '\\u{' + format(code, 'x') + '}'
        else:
            result += character
    return result + '"'


def render_environment(profile, reference):
    source = reference.read_text()
    for member, (name, kind) in BINDINGS.items():
        symbol = member.split('.')[-1]
        value = at(profile, name)
        expression = swift_string(value) if kind in ('string', 'url') else json.dumps(value, ensure_ascii=False)
        if kind == 'url':
            expression = 'URL(string: ' + expression + ')!'
        pattern = r'(?m)^(\s*static let ' + re.escape(symbol) + r'(?:\s*:\s*[^=\n]+)?\s*=\s*)[^\n]+'
        source, count = re.subn(pattern, lambda m: m.group(1) + expression, source)
        if count != 1:
            raise ValueError('Unexpected native configuration shape: ' + member)
    return source


def load(config):
    return json.loads(Path(config).read_text())
