---@alias RevenueCatCallback fun(result:any, errorMessage:string|nil, errorCode:string|nil)
---@alias RevenueCatOperation fun(params?:table|RevenueCatCallback, callback?:RevenueCatCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@alias RCProductType "INAPP"|"SUBS"
---@alias RCLogLevel "VERBOSE"|"DEBUG"|"INFO"|"WARN"|"ERROR"

---@class RCState
---@field platform "ios"|"android"
---@field version string
---@field frameworkVersion string
---@field isConfigured boolean
---@field logLevel RCLogLevel
---@field appUserID? string
---@field isAnonymous? boolean
---@field preferredLocale? string
---@field adTrackingEnabled? boolean
---@field purchasesAreCompletedBy? "REVENUECAT"|"MY_APP"
---@field isSandbox? boolean
---@field store? string
---@field healthDiagnostics? "DISABLED"|"CHECK_ONLY"|"REPORT" iOS build capability

---@class RCHealthProduct
---@field identifier string
---@field title? string
---@field status "valid"|"couldNotCheck"|"notFound"|"actionInProgress"|"needsAction"|"unknown"
---@field description string
---@field productIdentifier? string On offering packages
---@field productTitle? string On offering packages

---@class RCHealthOffering
---@field identifier string
---@field status "passed"|"failed"|"warning"
---@field packages RCHealthProduct[]

---@class RCHealthIssue
---@field code string
---@field appBundleId? string
---@field sdkBundleId? string
---@field products? RCHealthProduct[]
---@field offerings? RCHealthOffering[]

---@class RCHealthReport
---@field status "healthy"|"unhealthy"|"unknown"
---@field projectId? string
---@field appId? string
---@field warnings? RCHealthIssue[]
---@field error? RCHealthIssue
---@field products RCHealthProduct[]
---@field offerings RCHealthOffering[]
---@alias RCHealthCallback fun(report:RCHealthReport|nil, message:string|nil, code:string|nil)

---@class RCEntitlement
---@field identifier string
---@field isActive boolean
---@field productIdentifier string
---@field willRenew boolean
---@field isSandbox boolean
---@field periodType string
---@field verification? string
---@field expirationDateMillis? number
---@field latestPurchaseDateMillis? number
---@field originalPurchaseDateMillis? number
---@field store string

---@class RCCustomerInfo
---@field entitlements {all:table<string,RCEntitlement>, active:table<string,RCEntitlement>, verification:string}
---@field activeSubscriptions string[]
---@field allPurchasedProductIdentifiers string[]
---@field nonSubscriptionTransactions table[] Historical IDs may differ from purchase IDs
---@field originalAppUserId string
---@field requestDate string
---@field requestDateMillis number
---@field firstSeenMillis number
---@field latestExpirationDateMillis? number
---@field originalPurchaseDateMillis? number
---@field allExpirationDatesMillis table<string,number>
---@field allPurchaseDatesMillis table<string,number>
---@field subscriptionsByProductIdentifier table<string,table>
---@field managementURL? string

---@class RCTransaction
---@field productIdentifier string
---@field transactionIdentifier? string Store order ID, may be absent
---@field deduplicationKey? string Prefer rc.transactionKey on a purchase result
---@field purchaseDate string
---@field purchaseDateMillis number
---@field quantity? integer
---@field purchaseToken? string Only when explicitly requested
---@field originalJson? string Only when explicitly requested
---@field signature? string Only when explicitly requested

---@class RCPurchaseResult
---@field customerInfo RCCustomerInfo
---@field transaction RCTransaction
---@field productIdentifier? string
---@field method? string Included on the global purchaseCompleted event
---@field callId? integer Included on the global purchaseCompleted event

---@class RCSubscriptionOption
---@field id string
---@field productId string
---@field storeProductId string
---@field pricingPhases table[]
---@field tags string[]
---@field isPrepaid boolean
---@field isBasePlan boolean
---@field presentedOfferingContext? RCOfferingContext

---@class RCStoreProduct
---@field identifier string
---@field title string
---@field description string
---@field price number
---@field priceString string Localized by the store
---@field currencyCode? string
---@field productCategory "SUBSCRIPTION"|"NON_SUBSCRIPTION"|"UNKNOWN"
---@field productType string
---@field subscriptionPeriod? string
---@field introPrice? table
---@field discounts? table[]
---@field subscriptionOptions? RCSubscriptionOption[]
---@field defaultOption? RCSubscriptionOption
---@field presentedOfferingContext? RCOfferingContext

---@class RCPackage
---@field identifier string
---@field packageType string
---@field product RCStoreProduct
---@field offeringIdentifier? string
---@field presentedOfferingContext RCOfferingContext

---@class RCOffering
---@field identifier string
---@field serverDescription string
---@field metadata table
---@field availablePackages RCPackage[]
---@field monthly? RCPackage
---@field annual? RCPackage
---@field lifetime? RCPackage
---@field webCheckoutUrl? string

---@class RCOfferings
---@field all table<string,RCOffering>
---@field current? RCOffering

---@alias RCStateCallback fun(state:RCState|nil, message:string|nil, code:string|nil)
---@alias RCCustomerCallback fun(info:RCCustomerInfo|nil, message:string|nil, code:string|nil)
---@alias RCLoginCallback fun(result:{customerInfo:RCCustomerInfo, created:boolean}|nil, message:string|nil, code:string|nil)
---@alias RCOfferingsCallback fun(offers:RCOfferings|nil, message:string|nil, code:string|nil)
---@alias RCOfferingCallback fun(offer:RCOffering|nil, message:string|nil, code:string|nil)
---@alias RCProductsCallback fun(products:RCStoreProduct[]|nil, message:string|nil, code:string|nil)
---@alias RCPurchaseCallback fun(result:RCPurchaseResult|nil, message:string|nil, code:string|nil)
---@alias RCPaywallCallback fun(result:{result:string}|nil, message:string|nil, code:string|nil)
---@alias RCBooleanCallback fun(value:boolean|nil, message:string|nil, code:string|nil)
---@alias RCStringCallback fun(value:string|nil, message:string|nil, code:string|nil)
---@alias RCCurrencyCallback fun(value:{all:table<string,RCVirtualCurrency>}|nil, message:string|nil, code:string|nil)
---@alias RCCheckpointCallback fun(value:{customer:RCCustomerInfo, flow?:table}|nil, message:string|nil, code:string|nil)
---@alias RCOfferCallback fun(offer:RCSignedOffer|nil, message:string|nil, code:string|nil)
---@alias RCOfferListCallback fun(offers:RCSignedOffer[]|nil, message:string|nil, code:string|nil)

---@class RCVirtualCurrency
---@field code string
---@field name string
---@field balance integer
---@field serverDescription? string

---@class RCSignedOffer
---@field identifier string
---@field timestamp number
---@field signedDiscountHandle string One-time handle for this product and account

---@class RCConfiguration
---@field apiKey string Public mobile SDK key for this platform
---@field appUserID? string
---@field logLevel? RCLogLevel
---@field preferredLocale? string
---@field verificationMode? "DISABLED"|"INFORMATIONAL"
---@field deviceIdentifierCollectionMode? "AUTOMATIC"|"FUNCTIONAL"|"MANUAL_ONLY"
---@field purchasesAreCompletedBy? "REVENUECAT"|"MY_APP"
---@field autoSyncPurchases? boolean
---@field shouldShowInAppMessagesAutomatically? boolean
---@field adTrackingEnabled? boolean
---@field trackedEvents? boolean
---@field diagnosticsEnabled? boolean
---@field iamEnabled? boolean
---@field store? "PLAY_STORE"|"AMAZON"|"GALAXY"
---@field galaxyBillingMode? "PRODUCTION"|"TEST"|"ALWAYS_FAIL"
---@field debugEvents? boolean
---@field pendingTransactionsForPrepaidPlansEnabled? boolean
---@field storeKitVersion? "DEFAULT"|"STOREKIT_1"|"STOREKIT_2"
---@field networkTimeout? number iOS, seconds
---@field storeKit1Timeout? number iOS, seconds
---@field introEligibilityWarmupPriority? "USER_INITIATED"|"HIGH"|"MEDIUM"|"LOW"|"UTILITY"|"BACKGROUND"
---@field shouldShowPriceConsent? boolean
---@field userDefaultsSuiteName? string
---@field keychainAccessGroup? string
---@field useExternalPurchaseCustomLinks? boolean
---@field enableExternalPurchasesInSimulator? boolean

---@class RCCustomerQuery
---@field fetchPolicy? "CACHE_ONLY"|"FETCH_CURRENT"|"CACHED_OR_FETCHED"|"NOT_STALE_CACHED_OR_CURRENT"

---@class RCProductQuery
---@field type RCProductType
---@field productIdentifiers string[]

---@class RCPlacementQuery
---@field placementIdentifier string

---@class RCOfferingContext
---@field offeringIdentifier string
---@field placementIdentifier? string
---@field targetingContext? {ruleId:string, revision:integer}

---@class RCPresented
---@field presentedOfferingContext? RCOfferingContext
---@field offeringIdentifier? string
---@field placementIdentifier? string
---@field targetingContext? {ruleId:string, revision:integer}

---@class RCPurchase: RCPresented
---@field googleOldProductId? string
---@field googleIsPersonalizedPrice? boolean
---@field googleReplacementMode? integer
---@field storeReplacementMode? "WITHOUT_PRORATION"|"WITH_TIME_PRORATION"|"CHARGE_FULL_PRICE"|"CHARGE_PRORATED_PRICE"|"DEFERRED"
---@field addOnPackages? {packageIdentifier:string, expectedProductIdentifier?:string, presentedOfferingContext:RCOfferingContext}[]
---@field addOnStoreProducts? {productIdentifier:string, type:RCProductType}[]
---@field addOnSubscriptionOptions? {productIdentifier:string, optionIdentifier:string}[]
---@field includeStoreDetails? boolean
---@field quantity? integer
---@field seats? integer iOS StoreKit 2, multiseat subscriptions
---@field suppressStoreMultiSeatInvitationSheet? boolean iOS StoreKit 2
---@field signedDiscountHandle? string
---@field signedDiscountTimestamp? string|integer
---@field winBackOfferID? string
---@field introductoryOfferEligibilityJWS? string

---@class RCPackagePurchase: RCPurchase
---@field packageIdentifier string
---@field expectedProductIdentifier? string Recheck the SKU shown to the player

---@class RCProductPurchase: RCPurchase
---@field productIdentifier string
---@field type RCProductType
---@field googleBasePlanId? string

---@class RCOptionPurchase: RCPurchase
---@field productIdentifier string
---@field optionIdentifier string

---@class RCPaywallBase: RCPresented
---@field customVariables? table<string, string|boolean|number>
---@field displayCloseButton? boolean

---@class RCPaywall: RCPaywallBase
---@field presentationMode? "fullScreen"|"pageSheet"|"sheet"|"formSheet"|"automatic"
---@field useFullScreenPresentation? boolean
---@field fontName? string
---@field androidFontResource? string
---@field shouldBlockTouchEvents? boolean

---@class RCConditionalPaywall: RCPaywall
---@field requiredEntitlementIdentifier string

---@alias RCFrame {x:number, y:number, width:number, height:number}
---@class RCEmbeddedPaywall: RCPaywallBase
---@field frame? RCFrame
---@field customPurchaseLogic? boolean
---@field interceptPurchaseInitiation? boolean Only when the native template invokes its delegate. See docs/LIMITS.md.
---@field approvalTimeout? integer
---@field footer? boolean
---@field condensed? boolean

---Mutable selection returned by paywallParams. Add only the fields for one presentation mode.
---@class RCPaywallOptions: RCPaywall, RCEmbeddedPaywall
---@field requiredEntitlementIdentifier? string

---@class RCCheckpoint
---@field identifier string
---@field callId? string
---@field useCustomPaywallPresenter? boolean
---@field hasErrorDialogFactory? boolean
---@field customVariables? table<string,string|boolean|number>
---@field presentationMode? "DEFAULT"|"MODAL_FULL_SCREEN"|"MODAL_SHEET"

---@class RCCheckpointOutcome
---@field type "useDefault"|"suppress"|"show"
---@field dialog? {message:string, buttonTitle:string}

---@class RCIdentity
---@field source "apple"|"google"|"oidc"|"firebase"|"facebook"
---@field token string Sensitive. Never log the payload.
---@field email? string

---@class RCAmazonSync
---@field productIdentifier string
---@field receiptID string
---@field amazonUserID string
---@field purchaseTimeMillis integer
---@field isoCurrencyCode? string
---@field price? number

---@class RCOfferQuery: RCPresented
---@field productIdentifier? string Select by product or package
---@field packageIdentifier? string Supply the original offering context
---@field expectedProductIdentifier? string
---@field includeStoreDetails? boolean

---@class RCDiscountQuery: RCOfferQuery
---@field discountIdentifier string

---@class RCAdPrompt
---@field mediatorName string
---@field adUnitId string

---@class RCAdImpression: RCAdPrompt
---@field adFormat string
---@field impressionId string
---@field networkName? string
---@field rewardVerificationEnabled? boolean

---@class RCAdRevenue: RCAdImpression
---@field revenueMicros integer
---@field currency string
---@field precision string

---@class RCAdFailure: RCAdPrompt
---@field adFormat string
---@field mediatorErrorCode? integer

---@alias RCAttribute {value:string}|{clear:true}
---@alias RCSwitch {enabled:boolean}
---@alias RCDecision {requestId:string, proceed:boolean}
---@alias RCURL {url:string}
---@alias RCMessageType "BILLING_ISSUES"|"PRICE_INCREASE_CONSENT"|"GENERIC"|"WIN_BACK_OFFER"

---@alias RCEvent
---| "accessTokenUpdated"
---| "authenticationError"
---| "checkpointErrorRequested"
---| "checkpointPaywallRequested"
---| "customerCenterCustomAction"
---| "customerCenterDismissed"
---| "customerCenterFeedback"
---| "customerCenterManageSubscriptions"
---| "customerCenterManagementOption"
---| "customerCenterPromotionalOffer"
---| "customerCenterRefundCompleted"
---| "customerCenterRefundStarted"
---| "customerCenterRestoreCompleted"
---| "customerCenterRestoreError"
---| "customerCenterRestoreStarted"
---| "customerInfoUpdated"
---| "debugEvent"
---| "log"
---| "paywallApprovalExpired"
---| "paywallDismissed"
---| "paywallExitOfferPresented"
---| "paywallInteraction"
---| "paywallPurchaseCancelled"
---| "paywallPurchaseCompleted"
---| "paywallPurchaseError"
---| "paywallPurchaseInitiated"
---| "paywallPurchaseRequested"
---| "paywallPurchaseStarted"
---| "paywallRestoreCompleted"
---| "paywallRestoreError"
---| "paywallRestoreRequested"
---| "paywallRestoreStarted"
---| "paywallSizeChanged"
---| "paywallURLOpened"
---| "paywallWebCheckoutOpened"
---| "promotedPurchase"
---| "purchaseCompleted"
---| "purchasesError"
---| "trackedEvent"
---| "viewDismissed"

---RevenueCat for JasperEngine. Load once with require("revenuecat").
---All SDK operations run on the platform UI thread. Results/events arrive on the game thread.
---@class JasperRevenueCat
---@field configure fun(params:RCConfiguration, callback?:RCStateCallback, options?:NativeCallOptions):NativeCall?
---@field getState fun(params?:table|RCStateCallback, callback?:RCStateCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field getAppUserID fun(params?:table|RCStringCallback, callback?:RCStringCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field isAnonymous fun(params?:table|RCBooleanCallback, callback?:RCBooleanCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field logIn fun(params:{appUserID:string}, callback?:RCLoginCallback, options?:NativeCallOptions):NativeCall?
---@field logOut fun(params?:table|RCCustomerCallback, callback?:RCCustomerCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field logInWithIdentity fun(params:{identity:RCIdentity}, callback?:RCCustomerCallback, options?:NativeCallOptions):NativeCall?
---@field getCurrentAccessToken fun(params?:table|RCStringCallback, callback?:RCStringCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field setAuthenticationListener fun(params:RCSwitch, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field getCustomerInfo fun(params?:RCCustomerQuery|RCCustomerCallback, callback?:RCCustomerCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field invalidateCustomerInfoCache RevenueCatOperation
---@field getOfferings fun(params?:table|RCOfferingsCallback, callback?:RCOfferingsCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field getCurrentOfferingForPlacement fun(params:RCPlacementQuery, callback?:RCOfferingCallback, options?:NativeCallOptions):NativeCall?
---@field syncAttributesAndOfferingsIfNeeded fun(params?:table|RCOfferingsCallback, callback?:RCOfferingsCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field getProducts fun(params:RCProductQuery, callback?:RCProductsCallback, options?:NativeCallOptions):NativeCall?
---@field purchasePackage fun(params:RCPackagePurchase, callback?:RCPurchaseCallback, options?:NativeCallOptions):NativeCall?
---@field purchaseProduct fun(params:RCProductPurchase, callback?:RCPurchaseCallback, options?:NativeCallOptions):NativeCall?
---@field restorePurchases fun(params?:table|RCCustomerCallback, callback?:RCCustomerCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field syncPurchases fun(params?:table|RCCustomerCallback, callback?:RCCustomerCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field canMakePayments fun(params?:{features?:integer[]}|RCBooleanCallback, callback?:RCBooleanCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field getStorefront RevenueCatOperation
---@field getStorefrontLocale fun(params?:table|RCStringCallback, callback?:RCStringCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field checkTrialOrIntroductoryPriceEligibility fun(params:{productIdentifiers:string[]}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field presentPaywall fun(params?:RCPaywall|RCPaywallCallback, callback?:RCPaywallCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field presentPaywallIfNeeded fun(params:RCConditionalPaywall, callback?:RCPaywallCallback, options?:NativeCallOptions):NativeCall?
---@field presentCustomerCenter fun(params?:{displayCloseButton?:boolean}|RevenueCatCallback, callback?:RevenueCatCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field showPaywallView fun(params?:RCEmbeddedPaywall|RevenueCatCallback, callback?:RevenueCatCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field showCustomerCenterView fun(params?:{frame?:RCFrame, displayCloseButton?:boolean}|RevenueCatCallback, callback?:RevenueCatCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field setViewFrame fun(params:{frame:RCFrame}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field dismissView fun(params?:table|RCBooleanCallback, callback?:RCBooleanCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field resolvePaywallRequest fun(params:{requestId:string, result:"SUCCESS"|"ERROR"|"CANCELLATION", errorMessage?:string}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field resolvePaywallApproval fun(params:RCDecision, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field presentCheckpoint fun(params:RCCheckpoint, callback?:RCCheckpointCallback, options?:NativeCallOptions):NativeCall?
---@field completeCheckpointPaywall fun(params:{requestId:string, result:"CONTINUED"|"CLOSED"|"NAVIGATED_BACK"}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field resolveCheckpointError fun(params:{requestId:string, outcome?:RCCheckpointOutcome}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field detachCheckpoint fun(params:{callId:string, activePaywallRequestId?:string}, callback?:RCBooleanCallback, options?:NativeCallOptions):NativeCall?
---@field setAdTrackingEnabled fun(params:RCSwitch, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field presentPaywallPreview fun(params:RCURL, callback?:RCBooleanCallback, options?:NativeCallOptions):NativeCall?
---@field showManageSubscriptions RevenueCatOperation
---@field showInAppMessages fun(params?:{types?:RCMessageType[]}|RevenueCatCallback, callback?:RevenueCatCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field trackCustomPaywallImpression fun(params?:{paywallId?:string, offeringId?:string, presentedOfferingContext?:RCOfferingContext}|RCPresented|RevenueCatCallback, callback?:RevenueCatCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field isWebPurchaseRedemptionURL fun(params:RCURL, callback?:RCBooleanCallback, options?:NativeCallOptions):NativeCall?
---@field redeemWebPurchase fun(params:RCURL, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field getVirtualCurrencies fun(params?:table|RCCurrencyCallback, callback?:RCCurrencyCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field getCachedVirtualCurrencies fun(params?:table|RCCurrencyCallback, callback?:RCCurrencyCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field invalidateVirtualCurrenciesCache RevenueCatOperation
---@field spendVirtualCurrencies fun(params:{amounts:table<string,integer>, reference?:string}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field overridePreferredLocale fun(params?:{locale?:string}|RevenueCatCallback, callback?:RevenueCatCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field setLogLevel fun(params:{level:RCLogLevel}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setLogHandler fun(params:RCSwitch, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setTrackedEvents fun(params:RCSwitch, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setProxyURL fun(params?:{url?:string}|RevenueCatCallback, callback?:RevenueCatCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field getProxyURL fun(params?:table|RCStringCallback, callback?:RCStringCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall?
---@field setPurchasesAreCompletedBy fun(params:{value:"REVENUECAT"|"MY_APP"}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAllowSharingStoreAccount fun(params:RCSwitch, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAttributes fun(params:{attributes:table<string,any>}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field getAttributesForCurrentUser RevenueCatOperation
---@field setEmail fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setPhoneNumber fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setDisplayName fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setPushToken fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field collectDeviceIdentifiers RevenueCatOperation
---@field setAdjustID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAppsflyerID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setFBAnonymousID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setMparticleID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setCleverTapID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setKochavaDeviceID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setMixpanelDistinctID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setFirebaseAppInstanceID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setTenjinAnalyticsInstallationID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setOnesignalID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setOnesignalUserID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAirshipChannelID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setPostHogUserID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAirbridgeDeviceID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setSingularDeviceID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setMediaSource fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setCampaign fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAdGroup fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAd fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setKeyword fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setCreative fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setSolarEngineDistinctID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setSolarEngineAccountID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setSolarEngineVisitorID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAmplitudeUserID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAmplitudeDeviceID fun(params:RCAttribute, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAppsFlyerConversionData fun(params:{data:table}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field setAppstackAttributionParams fun(params:{data:table}, callback?:RCOfferingsCallback, options?:NativeCallOptions):NativeCall?
---@field trackAdDisplayed fun(params:{data:RCAdImpression}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field trackAdOpened fun(params:{data:RCAdImpression}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field trackAdRevenue fun(params:{data:RCAdRevenue}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field trackAdLoaded fun(params:{data:RCAdImpression}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field trackAdFailedToLoad fun(params:{data:RCAdFailure}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field trackAdRewardEarnedUnverified fun(params:{data:RCAdImpression}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field trackRewardedAdPromptShown fun(params:{data:RCAdPrompt}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field trackRewardedAdPromptAccepted fun(params:{data:RCAdPrompt}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field getAdRewards fun(params:{adUnitId:string}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field generateRewardVerificationToken fun(params:{impressionId:string}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field pollRewardVerification fun(params:{clientTransactionId:string, trackingMetadata?:table}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall?
---@field purchaseSubscriptionOption fun(params:RCOptionPurchase, callback?:RCPurchaseCallback, options?:NativeCallOptions):NativeCall? # Android only
---@field getAmazonLWAConsentStatus fun(params?:table|RCBooleanCallback, callback?:RCBooleanCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall? # Android only
---@field syncAmazonPurchase fun(params:RCAmazonSync, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # Android only
---@field setDebugEvents fun(params:RCSwitch, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # Android only
---@field getPromotionalOffer fun(params:RCDiscountQuery, callback?:RCOfferCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field getEligiblePromotionalOffers fun(params:RCOfferQuery, callback?:RCOfferListCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field getEligibleWinBackOffers fun(params:RCOfferQuery, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field presentCodeRedemptionSheet RevenueCatOperation # iOS only
---@field beginRefundRequestForProduct fun(params:{productIdentifier:string}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field beginRefundRequestForEntitlement fun(params:{entitlementIdentifier:string}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field beginRefundRequestForActiveEntitlement RevenueCatOperation # iOS only
---@field recordPurchase fun(params:{productIdentifier:string}, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field enableAdServicesAttributionTokenCollection RevenueCatOperation # iOS only
---@field setSimulatesAskToBuyInSandbox fun(params:RCSwitch, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field completePromotedPurchase fun(params:RCDecision, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field showPriceConsentIfNeeded RevenueCatOperation # iOS only
---@field getCachedOfferings fun(params?:table|RCOfferingsCallback, callback?:RCOfferingsCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall? # iOS only
---@field isSandbox fun(params?:table|RCBooleanCallback, callback?:RCBooleanCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall? # iOS only
---@field getMultiSeatInfo fun(params:RCOfferQuery, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field presentMultiSeatInvitationSheet fun(params:RCOfferQuery, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # iOS only
---@field checkSDKHealth fun(params?:table|RCBooleanCallback, callback?:RCBooleanCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall? # iOS only
---@field getSDKHealthReport fun(params?:table|RCHealthCallback, callback?:RCHealthCallback|NativeCallOptions, options?:NativeCallOptions):NativeCall? # iOS only
---@field setVerboseLogs fun(params:RCSwitch, callback?:RevenueCatCallback, options?:NativeCallOptions):NativeCall? # iOS only
local rc = { version = "1.0.0" }
local plugin = "JasperRevenueCat"

-- Public operation names. tools/check.py checks both native dispatch tables against these lists.
local shared = [[
configure getState getAppUserID isAnonymous logIn logOut logInWithIdentity
getCurrentAccessToken setAuthenticationListener getCustomerInfo invalidateCustomerInfoCache
getOfferings getCurrentOfferingForPlacement syncAttributesAndOfferingsIfNeeded getProducts
purchasePackage purchaseProduct restorePurchases syncPurchases canMakePayments getStorefront getStorefrontLocale
checkTrialOrIntroductoryPriceEligibility presentPaywall presentPaywallIfNeeded presentCustomerCenter
showPaywallView showCustomerCenterView setViewFrame dismissView resolvePaywallRequest resolvePaywallApproval
presentCheckpoint completeCheckpointPaywall resolveCheckpointError detachCheckpoint
setAdTrackingEnabled presentPaywallPreview showManageSubscriptions showInAppMessages trackCustomPaywallImpression
isWebPurchaseRedemptionURL redeemWebPurchase getVirtualCurrencies getCachedVirtualCurrencies
invalidateVirtualCurrenciesCache spendVirtualCurrencies overridePreferredLocale setLogLevel
setLogHandler setTrackedEvents setProxyURL getProxyURL setPurchasesAreCompletedBy setAllowSharingStoreAccount
setAttributes getAttributesForCurrentUser setEmail setPhoneNumber setDisplayName setPushToken
collectDeviceIdentifiers setAdjustID setAppsflyerID setFBAnonymousID setMparticleID setCleverTapID
setKochavaDeviceID setMixpanelDistinctID setFirebaseAppInstanceID setTenjinAnalyticsInstallationID
setOnesignalID setOnesignalUserID setAirshipChannelID setPostHogUserID setAirbridgeDeviceID
setSingularDeviceID setMediaSource setCampaign setAdGroup setAd setKeyword setCreative
setSolarEngineDistinctID setSolarEngineAccountID setSolarEngineVisitorID setAmplitudeUserID setAmplitudeDeviceID
setAppsFlyerConversionData setAppstackAttributionParams
trackAdDisplayed trackAdOpened trackAdRevenue trackAdLoaded trackAdFailedToLoad
trackAdRewardEarnedUnverified trackRewardedAdPromptShown trackRewardedAdPromptAccepted
getAdRewards generateRewardVerificationToken pollRewardVerification
]]
local android = [[
purchaseSubscriptionOption getAmazonLWAConsentStatus syncAmazonPurchase setDebugEvents
]]
local ios = [[
getPromotionalOffer getEligiblePromotionalOffers getEligibleWinBackOffers presentCodeRedemptionSheet
beginRefundRequestForProduct beginRefundRequestForEntitlement beginRefundRequestForActiveEntitlement
recordPurchase enableAdServicesAttributionTokenCollection setSimulatesAskToBuyInSandbox
completePromotedPurchase showPriceConsentIfNeeded getCachedOfferings isSandbox
getMultiSeatInfo presentMultiSeatInvitationSheet checkSDKHealth getSDKHealthReport setVerboseLogs
]]

local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

-- Jasper represents nested JSON null with a truthy sentinel. In particular,
-- an absent current offering must never look like a real package to Lua.
local function unpackNulls(value)
    if not Json or Json.null == nil then return value end
    if value == Json.null then return nil end
    if type(value) == "table" then
        for k, v in pairs(value) do value[k] = unpackNulls(v) end
    end
    return value
end

local function nonempty(value)
    return type(value) == "string" and value:find("%S") ~= nil
end

-- https://www.revenuecat.com/docs/customers/identifying-customers#blocked-app-user-ids
local blockedID = {["[object Object]"] = true}
for id in ("no_user null none nil (null) NaN unidentified undefined unknown anonymous guest -1 0 [] {}"):gmatch("%S+") do
    blockedID[id] = true
end
local function accountID(value)
    if not nonempty(value) or value:find("[/%z]") or blockedID[value] then return false end
    local count
    if utf8 and utf8.len then
        count = utf8.len(value)
    else
        count = select(2, value:gsub("[^\128-\191]", ""))
    end
    return count and count >= 1 and count <= 100
end

function rc.isAvailable()
    return Native ~= nil and Native.has(plugin, "dispatch") == true
end

function rc.platform()
    if rc.isAvailable() then return (Native.call(plugin, "platform")) end
end

function rc.isConfigured()
    return rc.isAvailable() and Native.call(plugin, "isConfigured") == true
end

---Check access from a CustomerInfo, including one returned by a listener.
---@param info RCCustomerInfo|nil
---@param identifier string
---@return boolean
function rc.hasEntitlement(info, identifier)
    local entitlements = type(info) == "table" and info.entitlements
    local active = type(entitlements) == "table" and entitlements.active
    local entry = type(active) == "table" and active[identifier]
    return type(entry) == "table" and entry.isActive == true
end

---Retain placement, targeting rule and offering when purchasing a displayed package.
---@param package RCPackage|{identifier:string, product?:RCStoreProduct, offeringIdentifier?:string, presentedOfferingContext:RCOfferingContext}
---@return RCPackagePurchase
function rc.packageParams(package)
    return {
        packageIdentifier = package.identifier,
        expectedProductIdentifier = package.product and package.product.identifier or nil,
        offeringIdentifier = package.offeringIdentifier,
        presentedOfferingContext = package.presentedOfferingContext
    }
end

---Build purchaseProduct arguments from an actual StoreProduct.
---@param product RCStoreProduct
---@return RCProductPurchase
function rc.productParams(product)
    local types = {SUBSCRIPTION = "SUBS", NON_SUBSCRIPTION = "INAPP"}
    return {
        productIdentifier = product.identifier,
        type = types[product.productCategory],
        presentedOfferingContext = product.presentedOfferingContext
    }
end

---For direct purchase results only. Never use a product ID or timestamp as a fallback.
---@param result RCPurchaseResult|nil
---@return string|nil
function rc.transactionKey(result)
    local tx = type(result) == "table" and result.transaction
    if type(tx) == "table" and nonempty(tx.deduplicationKey) then return tx.deduplicationKey end
    return nil
end

---@param event RCEvent
---@param handler fun(payload:any)
---@param owner? ScriptInstance|EntityHandle|Scene
---@overload fun(event:"customerInfoUpdated", handler:fun(info:RCCustomerInfo), owner?:any):integer?
---@overload fun(event:"purchaseCompleted"|"paywallPurchaseCompleted", handler:fun(result:RCPurchaseResult), owner?:any):integer?
---@overload fun(event:"paywallPurchaseInitiated", handler:fun(request:{requestId:string, packageBeingPurchased:RCPackage}), owner?:any):integer?
---@overload fun(event:"checkpointPaywallRequested", handler:fun(request:{callId:string, requestId:string, params:{offering:RCOffering, customVariables:table, presentationMode:string, checkpointIdentifier:string}}), owner?:any):integer?
---@overload fun(event:"checkpointErrorRequested", handler:fun(request:{callId:string, requestId:string, error:table}), owner?:any):integer?
---@return integer|nil
function rc.on(event, handler, owner)
    if not rc.isAvailable() then return nil end
    return Native.on(plugin, event, function(payload) handler(unpackNulls(payload)) end, owner)
end

function rc.off(token)
    if Native and token ~= nil then Native.off(token) end
end

---Use the option's store product ID without the Google base-plan suffix.
---@param option RCSubscriptionOption
---@return RCOptionPurchase
function rc.subscriptionOptionParams(option)
    return {
        productIdentifier = option.productId,
        optionIdentifier = option.id,
        presentedOfferingContext = option.presentedOfferingContext
    }
end

---RevenueCat paywalls are configured per offering. Retain the targeting decision.
---@param offering RCOffering
---@param requiredEntitlementIdentifier string For presentPaywallIfNeeded only
---@overload fun(offering:RCOffering):RCPaywallOptions
---@return RCConditionalPaywall
function rc.paywallParams(offering, requiredEntitlementIdentifier)
    local pkg = offering.availablePackages and offering.availablePackages[1]
    return {
        offeringIdentifier = offering.identifier,
        requiredEntitlementIdentifier = requiredEntitlementIdentifier,
        presentedOfferingContext = pkg and pkg.presentedOfferingContext
    }
end

local function enum(value, choices)
    if value == nil then return true end
    for name in choices:gmatch("%S+") do if value == name then return true end end
    return false
end

local function integer(value, low, high)
    return type(value) == "number" and value >= low and value <= high and value % 1 == 0
end

local function finite(value)
    return type(value) == "number" and value > -math.huge and value < math.huge
end

local function list(value, accepts)
    if type(value) ~= "table" or #value == 0 then return false end
    local count = 0
    for i, item in pairs(value) do
        if not integer(i, 1, #value) or not accepts(item) then return false end
        count = count + 1
    end
    return count == #value
end

local function validContext(ctx)
    if type(ctx) ~= "table" or not nonempty(ctx.offeringIdentifier) then return false end
    if ctx.placementIdentifier ~= nil and not nonempty(ctx.placementIdentifier) then return false end
    local target = ctx.targetingContext
    return target == nil or (type(target) == "table" and nonempty(target.ruleId)
        and integer(target.revision, 0, 2147483647))
end

local function typeOK(value)
    return value == "INAPP" or value == "SUBS"
end

local configurationFields = {}
for key in ([[
    apiKey appUserID logLevel preferredLocale verificationMode deviceIdentifierCollectionMode
    purchasesAreCompletedBy autoSyncPurchases shouldShowInAppMessagesAutomatically adTrackingEnabled
    trackedEvents diagnosticsEnabled iamEnabled store galaxyBillingMode debugEvents
    pendingTransactionsForPrepaidPlansEnabled storeKitVersion shouldShowPriceConsent
    userDefaultsSuiteName keychainAccessGroup useExternalPurchaseCustomLinks enableExternalPurchasesInSimulator
    networkTimeout storeKit1Timeout introEligibilityWarmupPriority _bridgeVersion
]]):gmatch("%S+") do configurationFields[key] = true end

local purchaseFields = {}
for key in ([[
    packageIdentifier expectedProductIdentifier productIdentifier optionIdentifier type offeringIdentifier placementIdentifier
    targetingContext presentedOfferingContext signedDiscountTimestamp signedDiscountHandle winBackOfferID
    googleBasePlanId googleOldProductId googleReplacementMode googleIsPersonalizedPrice
    storeReplacementMode addOnPackages addOnStoreProducts addOnSubscriptionOptions includeStoreDetails
    quantity seats suppressStoreMultiSeatInvitationSheet introductoryOfferEligibilityJWS _bridgeVersion
]]):gmatch("%S+") do purchaseFields[key] = true end

local function validatePurchase(method, p)
    -- Avoid starting a different purchase after misspelling a discount/option field.
    for key in pairs(p) do
        if not purchaseFields[key] then return "Unknown purchase parameter" end
    end
    if method == "purchasePackage" then
        if not nonempty(p.packageIdentifier) or not validContext(p.presentedOfferingContext)
            or p.productIdentifier or p.optionIdentifier or p.googleBasePlanId or p.type then
            return "Invalid package or offering context"
        end
    elseif not nonempty(p.productIdentifier) or p.packageIdentifier or p.expectedProductIdentifier ~= nil then
        return "Invalid productIdentifier"
    elseif method == "purchaseSubscriptionOption" then
        if not nonempty(p.optionIdentifier) or p.googleBasePlanId or p.type then return "Invalid optionIdentifier" end
    elseif p.optionIdentifier or not typeOK(p.type) then return "Expected type INAPP or SUBS" end
    if p.type == "INAPP" and (p.googleBasePlanId or p.googleOldProductId) then
        return "Base plan and replacement require a subscription"
    end
    local offers = 0
    for _, key in ipairs({"signedDiscountTimestamp", "signedDiscountHandle", "winBackOfferID",
            "introductoryOfferEligibilityJWS"}) do
        if p[key] ~= nil then offers = offers + 1 end
    end
    if offers > 1 then return "Choose a single offer" end
    if p.quantity ~= nil and not integer(p.quantity, 1, 10) then return "Expected quantity 1 to 10" end
    if p.seats ~= nil and (not integer(p.seats, 1, 2147483647) or p.quantity ~= nil or p.type == "INAPP") then
        return "Expected a positive seat count for a subscription without quantity"
    end
    if p.suppressStoreMultiSeatInvitationSheet ~= nil and (p.quantity ~= nil or p.type == "INAPP") then
        return "Expected a subscription for a multiseat invitation"
    end
    if p.googleReplacementMode ~= nil and (not integer(p.googleReplacementMode, 1, 6)
        or p.googleReplacementMode == 4) then
        return "Invalid googleReplacementMode"
    end
    if p.storeReplacementMode ~= nil then
        if p.googleReplacementMode or not enum(p.storeReplacementMode,
            "WITHOUT_PRORATION WITH_TIME_PRORATION CHARGE_FULL_PRICE CHARGE_PRORATED_PRICE DEFERRED") then
            return "Invalid or conflicting replacement modes"
        end
    end
    if (p.googleReplacementMode or p.storeReplacementMode) and not nonempty(p.googleOldProductId) then
        return "Replacement requires googleOldProductId"
    end
    for _, key in ipairs({"googleOldProductId", "googleBasePlanId", "introductoryOfferEligibilityJWS", "expectedProductIdentifier",
                            "winBackOfferID", "signedDiscountTimestamp", "signedDiscountHandle"}) do
        if p[key] ~= nil and not nonempty(p[key]) then return "Invalid " .. key end
    end
    local addOnCount = 0
    for _, key in ipairs({"addOnPackages", "addOnStoreProducts", "addOnSubscriptionOptions"}) do
        local items = p[key]
        if items ~= nil then
            if not list(items, function(item) return type(item) == "table" end) then
                return "Expected a list in " .. key
            end
            addOnCount = addOnCount + #items
            if p.type == "INAPP" or addOnCount > 49 then return "Expected up to 49 subscription add-ons" end
            for _, item in ipairs(items) do
                if key == "addOnPackages" then
                    if not nonempty(item.packageIdentifier) or not validContext(item.presentedOfferingContext) or
                        (item.expectedProductIdentifier ~= nil and not nonempty(item.expectedProductIdentifier)) or
                        (item.offeringIdentifier and item.offeringIdentifier ~= item.presentedOfferingContext.offeringIdentifier) then
                        return "Invalid add-on package"
                    end
                elseif not nonempty(item.productIdentifier) or
                    (key == "addOnSubscriptionOptions" and not nonempty(item.optionIdentifier)) or
                    (key == "addOnStoreProducts" and item.type ~= "SUBS") then return "Invalid " .. key end
            end
        end
    end
end

local paywallFields = {}
for key in ([[
    offeringIdentifier placementIdentifier targetingContext presentedOfferingContext _bridgeVersion
    customVariables displayCloseButton
]]):gmatch("%S+") do paywallFields[key] = true end
local modalFields = {presentationMode = true, useFullScreenPresentation = true, fontName = true,
    androidFontResource = true, shouldBlockTouchEvents = true}
local embeddedFields = {frame = true, customPurchaseLogic = true, interceptPurchaseInitiation = true,
    approvalTimeout = true, footer = true, condensed = true}

local function validate(method, p)
    if method == "showPaywallView" or method == "presentPaywall" or method == "presentPaywallIfNeeded" then
        -- Never open an unintended default paywall after a typo in a purchase handler or offering ID.
        local extra = method == "showPaywallView" and embeddedFields or modalFields
        local conditional = method == "presentPaywallIfNeeded"
        for key in pairs(p) do
            if not paywallFields[key] and not extra[key] and not (conditional and key == "requiredEntitlementIdentifier") then
                return "Invalid parameter for this paywall presentation"
            end
        end
        if conditional and not nonempty(p.requiredEntitlementIdentifier) then return "Missing entitlement identifier" end
        if p.condensed and not p.footer then return "Only a footer can be condensed" end
    end
    if (method == "logIn" or (method == "configure" and p.appUserID ~= nil)) and not accountID(p.appUserID) then
        return "Invalid appUserID. Use a unique player ID or omit it during anonymous configuration"
    end
    for _, key in ipairs({"enabled", "clear", "googleIsPersonalizedPrice", "includeStoreDetails", "trackedEvents",
            "debugEvents", "iamEnabled", "displayCloseButton", "autoSyncPurchases", "shouldBlockTouchEvents",
            "shouldShowInAppMessagesAutomatically", "shouldShowPriceConsent", "diagnosticsEnabled",
            "pendingTransactionsForPrepaidPlansEnabled", "useExternalPurchaseCustomLinks",
            "enableExternalPurchasesInSimulator", "proceed", "hasErrorDialogFactory", "useCustomPaywallPresenter",
            "adTrackingEnabled", "customPurchaseLogic", "footer", "condensed", "interceptPurchaseInitiation",
            "useFullScreenPresentation", "suppressStoreMultiSeatInvitationSheet"}) do
        if p[key] ~= nil and type(p[key]) ~= "boolean" then return "Invalid boolean " .. key end
    end
    if p.presentedOfferingContext ~= nil and not validContext(p.presentedOfferingContext) then
        return "Invalid presentedOfferingContext"
    end
    if (p.placementIdentifier or p.targetingContext) and not p.presentedOfferingContext
        and method ~= "getCurrentOfferingForPlacement" then
        return "Fetch the placement before using its context"
    end
    if p.frame ~= nil or method == "setViewFrame" then
        local f = p.frame
        if type(f) ~= "table" or not finite(f.x) or not finite(f.y)
            or not finite(f.width) or not finite(f.height)
            or f.x < 0 or f.y < 0 or f.width <= 0 or f.height <= 0
            or f.x + f.width > 1 or f.y + f.height > 1 then return "Invalid normalized view frame" end
    end
    if p.customPurchaseLogic and (method ~= "showPaywallView" or p.footer) then
        return "Use embedded paywall for custom purchase logic"
    end
    if p.interceptPurchaseInitiation and (method ~= "showPaywallView" or p.customPurchaseLogic) then
        return "Use an embedded paywall with native purchase logic for approval"
    end
    if p.approvalTimeout ~= nil and (not p.interceptPurchaseInitiation or not integer(p.approvalTimeout, 1, 300)) then
        return "Expected an approval timeout of 1 to 300 seconds"
    end
    if method == "resolvePaywallApproval" and (not nonempty(p.requestId) or type(p.proceed) ~= "boolean") then
        return "Expected requestId and proceed"
    end
    if (method == "presentPaywall" or method == "presentPaywallIfNeeded")
        and not enum(p.presentationMode, "fullScreen pageSheet sheet formSheet automatic") then
        return "Invalid paywall presentation mode"
    end
    if p.footer and p.customVariables then return "Legacy footers do not support custom variables" end
    if method == "resolvePaywallRequest" and (not p.result or not enum(p.result, "SUCCESS ERROR CANCELLATION")) then
        return "Invalid custom paywall result"
    end
    if (method == "completeCheckpointPaywall" or method == "resolveCheckpointError") and not nonempty(p.requestId) then
        return "Missing checkpoint requestId"
    end
    if method == "completeCheckpointPaywall"
        and (not p.result or not enum(p.result, "CONTINUED CLOSED NAVIGATED_BACK")) then
        return "Invalid checkpoint result"
    end
    if method == "presentCheckpoint" then
        if not nonempty(p.identifier) or #p.identifier > 255 or not p.identifier:match("^[a-zA-Z][a-zA-Z0-9_%-]*$") then
            return "Invalid checkpoint identifier"
        end
        if p.callId ~= nil and not nonempty(p.callId) then return "Invalid checkpoint callId" end
        if not enum(p.presentationMode, "DEFAULT MODAL_FULL_SCREEN MODAL_SHEET") then
            return "Invalid presentation mode"
        end
    elseif method == "detachCheckpoint" and (not nonempty(p.callId) or
        (p.activePaywallRequestId ~= nil and not nonempty(p.activePaywallRequestId))) then
        return "Invalid checkpoint callId or presentation request"
    end
    if method == "resolveCheckpointError" and p.outcome ~= nil then
        local o = p.outcome
        if type(o) ~= "table" or not o.type or not enum(o.type, "useDefault suppress show") or
            (o.type == "show" and (type(o.dialog) ~= "table" or not nonempty(o.dialog.message)
                or not nonempty(o.dialog.buttonTitle))) then return "Invalid checkpoint dialog" end
    end
    if p.customVariables ~= nil then
        if type(p.customVariables) ~= "table" then return "Expected customVariables dictionary" end
        for key, value in pairs(p.customVariables) do
            if not nonempty(key) or not (type(value) == "string" or type(value) == "boolean" or finite(value)) then
                return "Invalid custom paywall variable"
            end
        end
    end
    if method == "purchaseProduct" or method == "purchasePackage" or method == "purchaseSubscriptionOption" then
        return validatePurchase(method, p)
    elseif method == "configure" then
        for key in pairs(p) do
            if not configurationFields[key] then return "Unknown configuration parameter" end
        end
        for _, name in ipairs({"preferredLocale", "userDefaultsSuiteName", "keychainAccessGroup"}) do
            if p[name] ~= nil and not nonempty(p[name]) then return "Invalid " .. name end
        end
        for _, name in ipairs({"networkTimeout", "storeKit1Timeout"}) do
            if p[name] ~= nil and (not finite(p[name]) or p[name] <= 0) then return "Invalid " .. name end
        end
        if not nonempty(p.apiKey) or not p.apiKey:match("^%a+_%S+$") or
            not enum(p.apiKey:match("^(%a+)_"), "appl goog test amzn galx") then
            return "Expected a public mobile SDK key"
        end
        if not enum(p.store, "PLAY_STORE AMAZON GALAXY")
            or not enum(p.purchasesAreCompletedBy, "REVENUECAT MY_APP")
            or not enum(p.verificationMode, "INFORMATIONAL DISABLED")
            or not enum(p.storeKitVersion, "DEFAULT STOREKIT_1 STOREKIT_2")
            or not enum(p.introEligibilityWarmupPriority, "USER_INITIATED HIGH MEDIUM LOW UTILITY BACKGROUND")
            or not enum(p.deviceIdentifierCollectionMode, "AUTOMATIC FUNCTIONAL MANUAL_ONLY")
            or not enum(p.galaxyBillingMode, "PRODUCTION TEST ALWAYS_FAIL")
            or not enum(p.logLevel, "VERBOSE DEBUG INFO WARN ERROR") then return "Invalid configuration enum" end
    elseif method == "getProducts" or method == "checkTrialOrIntroductoryPriceEligibility" then
        if method == "getProducts" and not typeOK(p.type) then return "Expected type INAPP or SUBS" end
        if not list(p.productIdentifiers, nonempty) then return "Expected productIdentifiers array" end
    elseif method == "getCustomerInfo" and not enum(p.fetchPolicy,
        "CACHE_ONLY FETCH_CURRENT NOT_STALE_CACHED_OR_CURRENT CACHED_OR_FETCHED") then
        return "Invalid cache policy"
    elseif method == "canMakePayments" and p.features ~= nil and
        not list(p.features, function(v) return integer(v, 0, 2) end) then
        return "Invalid billing feature"
    elseif method == "showInAppMessages" and p.types ~= nil and not list(p.types, function(value)
        return enum(value, "BILLING_ISSUES PRICE_INCREASE_CONSENT GENERIC WIN_BACK_OFFER")
    end) then
        return "Invalid store message type"
    elseif method == "setAttributes" then
        if type(p.attributes) ~= "table" or not next(p.attributes) then return "Missing attributes" end
        for key, v in pairs(p.attributes) do
            if not nonempty(key) or not (type(v) == "string" or (Json and v == Json.null)) then
                return "Expected string attributes or Json.null"
            end
        end
    elseif method == "setLogLevel" and (not p.level or not enum(p.level, "VERBOSE DEBUG INFO WARN ERROR")) then
        return "Invalid log level"
    elseif method == "setPurchasesAreCompletedBy" and (not p.value or not enum(p.value, "REVENUECAT MY_APP")) then
        return "Expected REVENUECAT or MY_APP"
    elseif method == "spendVirtualCurrencies" then
        if type(p.amounts) ~= "table" or not next(p.amounts) then return "Missing amounts" end
        for key, value in pairs(p.amounts) do
            if not nonempty(key) or not integer(value, 1, 2147483647) then return "Invalid currency amount" end
        end
    elseif method:match("^trackAd") or method:match("^trackRewardedAd") then
        local d = p.data
        if type(d) ~= "table" or not nonempty(d.mediatorName) or not nonempty(d.adUnitId) then
            return "Expected mediatorName and adUnitId in data"
        end
        if method:match("^trackAd") then
            if not nonempty(d.adFormat) or (method ~= "trackAdFailedToLoad" and not nonempty(d.impressionId)) then
                return "Invalid adFormat or impressionId"
            end
        end
        if method == "trackAdRevenue" and (not integer(d.revenueMicros, 0, 9007199254740991)
            or not nonempty(d.currency) or not nonempty(d.precision)) then return "Invalid ad revenue" end
    end
end


local function prepare(method, params)
    if not nonempty(method) then return "_invalid", {reason = "Expected an operation name"} end
    if type(params) ~= "table" then return "_invalid", {reason = "Expected an options table"} end
    local p = copy(params)
    -- Force object encoding even if the caller passed an empty table.
    p._bridgeVersion = rc.version
    if type(p.customVariables) == "table" and next(p.customVariables) == nil then p.customVariables = nil end
    if method == "getEligibleWinBackOffers" or method == "getPromotionalOffer" or
       method == "getMultiSeatInfo" or method == "presentMultiSeatInvitationSheet" or
       method == "getEligiblePromotionalOffers" or method == "purchasePackage" or method == "purchaseProduct" or
       method == "purchaseSubscriptionOption" or method == "showPaywallView" or method == "presentPaywall" or
       method == "presentPaywallIfNeeded" or method == "trackCustomPaywallImpression" then
        local context = p.presentedOfferingContext
        if type(context) == "table" then
            if (p.offeringIdentifier and p.offeringIdentifier ~= context.offeringIdentifier) or
               (p.placementIdentifier and p.placementIdentifier ~= context.placementIdentifier) or
               (p.targetingContext and (type(p.targetingContext) ~= "table" or
                    type(context.targetingContext) ~= "table" or
                    p.targetingContext.ruleId ~= context.targetingContext.ruleId or
                    p.targetingContext.revision ~= context.targetingContext.revision)) then
                return "_invalid", {reason = "Conflicting presented offering context"}
            end
            p.offeringIdentifier = context.offeringIdentifier
        elseif p.offeringIdentifier and context == nil then
            p.presentedOfferingContext = {
                offeringIdentifier = p.offeringIdentifier, placementIdentifier = p.placementIdentifier,
                targetingContext = p.targetingContext
            }
        end
        if method == "trackCustomPaywallImpression" then
            if p.offeringIdentifier and p.offeringId and p.offeringIdentifier ~= p.offeringId then
                return "_invalid", {reason = "Conflicting impression offering"}
            end
            p.offeringId = p.offeringId or p.offeringIdentifier
        end
        if type(p.signedDiscountTimestamp) == "number" then
            if not integer(p.signedDiscountTimestamp, 0, 9007199254740991) then
                return "_invalid", {reason = "Invalid discount timestamp"}
            end
            p.signedDiscountTimestamp = string.format("%.0f", p.signedDiscountTimestamp)
        end
    end
    local invalid = validate(method, p)
    if invalid then return "_invalid", {reason = invalid} end
    return method, p
end

---@param method string
---@param params? table|RevenueCatCallback
---@param callback? RevenueCatCallback|NativeCallOptions
---@param options? NativeCallOptions
---@return NativeCall|nil
function rc.request(method, params, callback, options)
    local response = type(callback) == "function" and callback or nil
    if type(params) == "function" then
        if type(callback) == "table" then options = callback end
        response, params = params, {}
    end
    if not rc.isAvailable() then
        if response then response(nil, "JasperEngine Native API unavailable", "unavailable") end
        return nil
    end
    if params == nil then params = {} end
    local action, args = prepare(method, params)
    local opts = copy(options or {})
    opts.thread = "main"
    -- Checkpoints only call back on passage. When native UI backs out silently,
    -- Jasper cancels the waiter and the native plugin detaches its delegates.
    if action == "presentCheckpoint" and opts.timeout == nil then opts.timeout = 300 end
    return Native.callAsync(plugin, "dispatch", {action, args}, function(result, message, code)
        if response then response(unpackNulls(result), message, code) end
    end, opts)
end

local platforms = {}
local function expose(names, platform)
    for name in names:gmatch("%S+") do
        platforms[name] = platform
        rc[name] = function(...) return rc.request(name, ...) end
    end
end
expose(shared, "both")
expose(android, "android")
expose(ios, "ios")

---Platform coverage only. Store eligibility, OS version and configuration still apply.
function rc.supports(name)
    local target = platforms[name]
    if not target then return false end
    local platform = rc.platform()
    return platform ~= nil and (target == "both" or target == platform)
end

return rc
