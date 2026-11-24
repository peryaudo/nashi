# API usage in TARGET_APPS

Written by `tools/api-usage/run` from the clones under `apps/`, each at the commit
`apps/PINS.json` pins it to; never edited by hand.
`tools/api-usage/README.md` says how each number is counted. The counts are syntactic:
every `#if` branch is read, a capitalized name is taken for a type, the types an app
declares itself are left out for that app, and a member written after a value (`.name`)
is counted under its name alone because the type of the value is not known.

## Apps

| App | Pinned commit | Swift files | Swift files not tallied | ObjC sources (.m, .mm) | Headers (.h) | `@objc` | `@objcMembers` | `#selector` | `#if os(iOS)` | `#if canImport(UIKit)` | Symbolic links not followed |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Bark | `a5c1cf5e0ff273c04d252d71c78b58f149e7c274` | 160 | 0 | 0 | 0 | 22 | 0 | 24 | 4 | 0 | 1 |
| BookPlayer | `ef291a71670cd6cb8b68e4715acb6b4f36659538` | 666 | 0 | 0 | 9 | 78 | 0 | 21 | 7 | 1 | 0 |
| Hackers | `bac24ea7bd86307c3fef26626dd348d71f38aae6` | 149 | 0 | 0 | 0 | 3 | 0 | 3 | 0 | 0 | 0 |
| IceCubesApp | `98098b9c4b5928f89f338203193c2bf40ab7f38c` | 431 | 0 | 0 | 0 | 1 | 0 | 1 | 3 | 3 | 1 |
| NetNewsWire | `cea2aeccf088020179e8455382a9b7728c7ff4f5` | 766 | 0 | 10 | 15 | 511 | 0 | 422 | 43 | 2 | 0 |
| Tofu | `efacfc52a01db20d299cfa67e2c5e98a4f7d0896` | 31 | 0 | 0 | 0 | 6 | 0 | 6 | 0 | 0 | 0 |
| clean-architecture-swiftui | `9eca97b8cfff96a14084b564b1fefd949c93d232` | 63 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| damus | `4a94f666d7e159e380e10b4dbbb2967d1688709e` | 701 | 0 | 0 | 174 | 18 | 0 | 20 | 0 | 0 | 21 |
| dimeApp | `300b6286b9a74e7d9d7ca5aa63902f540a9b20fe` | 102 | 0 | 0 | 0 | 2 | 0 | 5 | 4 | 1 | 0 |
| firefox-ios | `d1d60f1066993896af9778130ce3fb56ee87cfdd` | 3392 | 0 | 4 | 16 | 447 | 6 | 437 | 3 | 6 | 0 |
| kickstarter-ios-oss | `2c710dec9ec2e96f3739a42078c77c7306d1f066` | 2048 | 0 | 0 | 1 | 150 | 0 | 149 | 1 | 0 | 0 |
| mastodon-ios | `2c165fcf91318b2b95643fcdd3c6f2dc3ca8dfd0` | 614 | 0 | 0 | 0 | 59 | 0 | 41 | 13 | 0 | 0 |
| mlem | `69e3081344c59805c167db92522cacd206c9ff6a` | 2125 | 0 | 0 | 0 | 6 | 0 | 5 | 4 | 0 | 0 |
| nextcloud-ios | `21dd058f29c4caf83847cc7486e8b3168e2b9294` | 515 | 0 | 4 | 9 | 379 | 0 | 104 | 0 | 0 | 0 |
| nos | `0ea8218450de1000e75bf12e21dccbfbbbdb4913` | 360 | 0 | 0 | 0 | 96 | 0 | 3 | 4 | 0 | 0 |
| pocket-casts-ios | `5090c4447bca907efe4d72101293f0ba4c1214a2` | 1866 | 0 | 4 | 6 | 747 | 1 | 768 | 10 | 3 | 2 |
| raivo-otp-ios-application | `8ea4901b49996b9237d8e937aa2fa14890f2d43d` | 141 | 1 | 0 | 0 | 27 | 0 | 3 | 0 | 0 | 0 |
| sample-backyard-birds | `1843d5655bf884b501e2889ad9862ec58978fdbe` | 114 | 0 | 0 | 0 | 0 | 0 | 0 | 9 | 1 | 0 |
| sample-food-truck | `3954a769e99f3cc53297d94f2b960ceb2665b3d6` | 82 | 0 | 0 | 0 | 0 | 0 | 0 | 62 | 5 | 0 |
| syncups | `170bc1ad7b0ec1e64606d7c45c54456a0f26b04c` | 16 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Total** | | 14342 | 1 | 22 | 230 | 2552 | 7 | 2012 | 167 | 22 | 25 |

## Imports

440 modules.

| Module | Import declarations | Apps |
|---|---:|---:|
| `Foundation` | 6505 | 20 |
| `SwiftUI` | 3176 | 20 |
| `UIKit` | 2748 | 18 |
| `XCTest` | 1887 | 16 |
| `Common` | 1287 | 1 |
| `Rest` | 964 | 1 |
| `KsApi` | 811 | 1 |
| `Shared` | 686 | 2 |
| `Prelude` | 682 | 1 |
| `Library` | 657 | 1 |
| `Client` | 632 | 1 |
| `PocketCastsUtils` | 622 | 1 |
| `PocketCastsDataModel` | 618 | 1 |
| `Combine` | 571 | 16 |
| `PocketCastsServer` | 488 | 1 |
| `ReactiveSwift` | 420 | 1 |
| `MozillaAppServices` | 385 | 1 |
| `KsApiTestHelpers` | 382 | 1 |
| `MlemMiddleware` | 345 | 1 |
| `BookPlayerKit` | 340 | 1 |
| `GraphAPI` | 335 | 1 |
| `KDS` | 319 | 1 |
| `ApolloAPI` | 312 | 1 |
| `WebKit` | 289 | 12 |
| `NextcloudKit` | 287 | 1 |
| `LibraryTestHelpers` | 266 | 1 |
| `Models` | 240 | 1 |
| `MastodonSDK` | 223 | 1 |
| `RSCore` | 219 | 1 |
| `Redux` | 218 | 1 |
| `Storage` | 209 | 1 |
| `Account` | 199 | 3 |
| `Testing` | 194 | 12 |
| `DesignSystem` | 185 | 3 |
| `Glean` | 175 | 1 |
| `Env` | 162 | 1 |
| `ReactiveExtensions_TestHelpers` | 160 | 1 |
| `ApolloTestSupport` | 154 | 1 |
| `AppKit` | 153 | 4 |
| `CoreData` | 151 | 4 |
| `MastodonLocalization` | 144 | 1 |
| `NetworkClient` | 138 | 1 |
| `MastodonCore` | 133 | 1 |
| `os` | 133 | 12 |
| `AVFoundation` | 132 | 13 |
| `Articles` | 130 | 1 |
| `Dependencies` | 129 | 3 |
| `WidgetKit` | 129 | 11 |
| `Theming` | 122 | 1 |
| `SwiftData` | 119 | 5 |
| `MastodonAsset` | 116 | 1 |
| `ComponentLibrary` | 110 | 1 |
| `UniformTypeIdentifiers` | 110 | 15 |
| `Kingfisher` | 108 | 6 |
| `ReactiveExtensions` | 108 | 1 |
| `Kickstarter_Framework` | 107 | 1 |
| `RSWeb` | 102 | 1 |
| `RealmSwift` | 99 | 3 |
| `damus` | 95 | 1 |
| `Actions` | 92 | 1 |
| `Observation` | 90 | 9 |
| `WebEngine` | 89 | 1 |
| `Domain` | 84 | 1 |
| `Icons` | 83 | 1 |
| `RSParser` | 81 | 1 |
| `TestKit` | 80 | 1 |
| `podcasts` | 77 | 1 |
| `SnapshotTesting` | 71 | 2 |
| `PackageDescription` | 70 | 13 |
| `Logger` | 65 | 1 |
| `UserNotifications` | 64 | 11 |
| `AppIntents` | 62 | 10 |
| `MastodonUI` | 62 | 1 |
| `BookPlayer` | 60 | 1 |
| `EndOfYear` | 57 | 1 |
| `SiteImageView` | 56 | 1 |
| `BackyardBirdsData` | 55 | 1 |
| `ComponentViews` | 55 | 1 |
| `MozillaRustComponents` | 55 | 1 |
| `QuickAnswersKit` | 55 | 1 |
| `SafariServices` | 54 | 10 |
| `StoreKit` | 53 | 12 |
| `GRDB` | 52 | 2 |
| `Images` | 52 | 1 |
| `Photos` | 51 | 8 |
| `SummarizeKit` | 51 | 1 |
| `SwiftProtobuf` | 49 | 1 |
| `Intents` | 46 | 10 |
| `StatusKit` | 46 | 1 |
| `CryptoKit` | 43 | 12 |
| `AuthenticationServices` | 42 | 10 |
| `FoodTruckKit` | 42 | 1 |
| `Haptics` | 42 | 1 |
| `BookPlayerWatchKit` | 39 | 1 |
| `Apollo` | 38 | 1 |
| `AppAttestKit` | 37 | 1 |
| `ActivityLog` | 36 | 1 |
| `PhotosUI` | 36 | 9 |
| `AVKit` | 35 | 10 |
| `ModifiedCopy` | 34 | 1 |
| `LucidBanner` | 33 | 1 |
| `Prelude_UIKit` | 33 | 1 |
| `OSLog` | 31 | 6 |
| `RxSwift` | 31 | 1 |
| `Sentry` | 31 | 5 |
| `LemmyMarkdownUI` | 30 | 1 |
| `Nuke` | 30 | 2 |
| `RxCocoa` | 30 | 1 |
| `ToolbarKit` | 30 | 1 |
| `Alamofire` | 29 | 4 |
| `AppAccount` | 29 | 1 |
| `RSDatabase` | 29 | 1 |
| `MessageUI` | 28 | 8 |
| `RSDatabaseObjC` | 28 | 1 |
| `Secrets` | 28 | 1 |
| `TipKit` | 28 | 4 |
| `WatchKit` | 28 | 4 |
| `NukeUI` | 27 | 2 |
| `MlemBackend` | 26 | 1 |
| `Security` | 26 | 6 |
| `CountriesSwiftUI` | 25 | 1 |
| `VPNKit` | 25 | 1 |
| `EmojiText` | 24 | 1 |
| `GraphAPITestMocks` | 24 | 1 |
| `TabDataStore` | 24 | 1 |
| `Experimentation` | 23 | 1 |
| `Lottie` | 23 | 2 |
| `MappaMundi` | 23 | 1 |
| `Timeline` | 23 | 1 |
| `OnboardingKit` | 22 | 1 |
| `LLMKit` | 21 | 1 |
| `MediaPlayer` | 21 | 4 |
| `PassKit` | 21 | 2 |
| `BackyardBirdsUI` | 20 | 1 |
| `CloudKit` | 20 | 4 |
| `CoreGraphics` | 20 | 11 |
| `MobileCoreServices` | 20 | 9 |
| `Nextcloud` | 20 | 1 |
| `SwiftOverlayShims` | 20 | 1 |
| `SwiftUINavigation` | 20 | 2 |
| `ArticlesDatabase` | 19 | 1 |
| `Network` | 19 | 7 |
| `RevenueCat` | 19 | 2 |
| `Synchronization` | 19 | 3 |
| `Eureka` | 18 | 1 |
| `ErrorLog` | 17 | 1 |
| `NetNewsWire` | 17 | 1 |
| `RSTree` | 17 | 1 |
| `WebCompatReporterKit` | 17 | 1 |
| `LayeredArtworkLibrary` | 16 | 1 |
| `Material` | 16 | 1 |
| `ServerDrivenUI` | 16 | 1 |
| `SnapKit` | 16 | 2 |
| `CoreDataStack` | 15 | 1 |
| `CoreMedia` | 15 | 5 |
| `DifferenceKit` | 15 | 1 |
| `GCDWebServers` | 15 | 1 |
| `ImageIO` | 15 | 8 |
| `AlamofireImage` | 14 | 2 |
| `BackgroundTasks` | 14 | 6 |
| `LocalAuthentication` | 14 | 5 |
| `MetaTextKit` | 14 | 1 |
| `NaturalLanguage` | 14 | 6 |
| `Charts` | 13 | 4 |
| `FoundationModels` | 13 | 3 |
| `IntentsUI` | 13 | 3 |
| `MLPAKit` | 13 | 1 |
| `MastodonMeta` | 13 | 1 |
| `Media` | 13 | 1 |
| `SDWebImageSwiftUI` | 13 | 2 |
| `SJUtils` | 13 | 1 |
| `SwiftSoup` | 13 | 5 |
| `FlatBuffers` | 12 | 1 |
| `LinkPresentation` | 12 | 6 |
| `Networking` | 12 | 1 |
| `PDFKit` | 12 | 2 |
| `SDWebImage` | 12 | 4 |
| `SwipeCellKit` | 12 | 2 |
| `SyncDatabase` | 12 | 1 |
| `ViewInspector` | 12 | 3 |
| `secp256k1` | 12 | 2 |
| `CommonCrypto` | 11 | 6 |
| `CoreSpotlight` | 11 | 3 |
| `Data` | 11 | 1 |
| `MastodonCommon` | 11 | 1 |
| `QuickSwipes` | 11 | 1 |
| `WatchConnectivity` | 11 | 3 |
| `CarPlay` | 10 | 2 |
| `CloudKitSync` | 10 | 1 |
| `CoreImage` | 10 | 8 |
| `Firefox_Focus` | 10 | 1 |
| `Firefox_Klar` | 10 | 1 |
| `GameplayKit` | 10 | 1 |
| `JellyfinAPI` | 10 | 1 |
| `RxDataSources` | 10 | 1 |
| `Themeable` | 10 | 1 |
| `X509` | 10 | 1 |
| `CoreHaptics` | 9 | 5 |
| `OneTimePassword` | 9 | 1 |
| `QuickLook` | 9 | 4 |
| `SwiftyJSON` | 9 | 2 |
| `Accelerate` | 8 | 3 |
| `ActivityKit` | 8 | 3 |
| `Comments` | 8 | 1 |
| `DebugSnapshots` | 8 | 1 |
| `EmojiPicker` | 8 | 1 |
| `FaviconFinder` | 8 | 1 |
| `FirebaseCrashlytics` | 8 | 2 |
| `MenuKit` | 8 | 1 |
| `MlemLogger` | 8 | 1 |
| `Negentropy` | 8 | 1 |
| `NostrSDK` | 8 | 2 |
| `Sharing` | 8 | 1 |
| `Speech` | 8 | 2 |
| `Starscream` | 8 | 1 |
| `CoreLocation` | 7 | 2 |
| `DeviceCheck` | 7 | 1 |
| `FeedFinder` | 7 | 1 |
| `FileProvider` | 7 | 1 |
| `Firebase` | 7 | 3 |
| `Get` | 7 | 1 |
| `MediaUI` | 7 | 1 |
| `Onboarding` | 7 | 1 |
| `ServerDrivenUITestHelpers` | 7 | 1 |
| `Stripe` | 7 | 1 |
| `StripePaymentSheet` | 7 | 1 |
| `UIHelpers` | 7 | 1 |
| `AppShortcuts` | 6 | 1 |
| `AppTrackingTransparency` | 6 | 1 |
| `CodeScanner` | 6 | 2 |
| `Flow` | 6 | 1 |
| `GoogleCast` | 6 | 1 |
| `HTMLMetadata` | 6 | 1 |
| `IdentifiedCollections` | 6 | 1 |
| `KeychainSwift` | 6 | 1 |
| `Localizations` | 6 | 1 |
| `NewsBlur` | 6 | 1 |
| `Semaphore` | 6 | 1 |
| `SwiftyStoreKit` | 6 | 2 |
| `AutomatticTracks` | 5 | 1 |
| `CoreFoundation` | 5 | 4 |
| `CustomDump` | 5 | 1 |
| `DropDown` | 5 | 2 |
| `EasyTipView` | 5 | 1 |
| `EmojiKit` | 5 | 1 |
| `FediverseEvents` | 5 | 1 |
| `FirebaseRemoteConfig` | 5 | 2 |
| `JWTKit` | 5 | 1 |
| `KeychainAccess` | 5 | 3 |
| `MarkdownUI` | 5 | 1 |
| `Meta` | 5 | 1 |
| `OrderedCollections` | 5 | 3 |
| `PlaybackKit` | 5 | 1 |
| `Popovers` | 5 | 1 |
| `SQLite3` | 5 | 2 |
| `Translation` | 5 | 3 |
| `AVFAudio` | 4 | 3 |
| `AutomatticRemoteLogging` | 4 | 1 |
| `CasePaths` | 4 | 1 |
| `DirectoryWatcher` | 4 | 1 |
| `EFQRCode` | 4 | 1 |
| `FocusAppServices` | 4 | 1 |
| `Inject` | 4 | 1 |
| `MastodonExtension` | 4 | 1 |
| `Moya` | 4 | 1 |
| `ObjectiveC` | 4 | 2 |
| `PocketCastsAnalytics` | 4 | 1 |
| `RegexBuilder` | 4 | 4 |
| `SDWebImageWebPCoder` | 4 | 2 |
| `SVProgressHUD` | 4 | 1 |
| `SwiftASN1` | 4 | 1 |
| `SwiftyBeaver` | 4 | 2 |
| `Sync` | 4 | 1 |
| `SyncUps` | 4 | 1 |
| `SystemConfiguration` | 4 | 4 |
| `VisionKit` | 4 | 2 |
| `WeatherKit` | 4 | 1 |
| `AudioToolbox` | 3 | 3 |
| `Authentication` | 3 | 1 |
| `Base32` | 3 | 1 |
| `ClockKit` | 3 | 2 |
| `ConfettiSwiftUI` | 3 | 1 |
| `ContentBlockingGenerator` | 3 | 1 |
| `Conversations` | 3 | 1 |
| `CoreMotion` | 3 | 2 |
| `CoreTelephony` | 3 | 2 |
| `CryptoSwift` | 3 | 2 |
| `Darwin` | 3 | 3 |
| `Deferred` | 3 | 1 |
| `DependenciesMacros` | 3 | 1 |
| `Down` | 3 | 1 |
| `Explore` | 3 | 1 |
| `FacebookCore` | 3 | 1 |
| `Feed` | 3 | 1 |
| `Haptica` | 3 | 1 |
| `IssueReporting` | 3 | 1 |
| `JLRoutes` | 3 | 1 |
| `Kanna` | 3 | 1 |
| `MarkdownKit` | 3 | 1 |
| `MastoParse` | 3 | 1 |
| `MobileVLCKit` | 3 | 1 |
| `NIOHTTP1` | 3 | 1 |
| `NSObject_Rx` | 3 | 1 |
| `Notifications` | 3 | 1 |
| `QuartzCore` | 3 | 2 |
| `Segment` | 3 | 1 |
| `Social` | 3 | 3 |
| `SwiftDraw` | 3 | 1 |
| `SwiftUIIntrospect` | 3 | 1 |
| `SwipeActions` | 3 | 1 |
| `Tofu` | 3 | 1 |
| `UIComponents` | 3 | 1 |
| `URLEncoder` | 3 | 1 |
| `Valet` | 3 | 1 |
| `WebDataTransfer` | 3 | 1 |
| `WhatsNew` | 3 | 1 |
| `ZipArchive` | 3 | 2 |
| `secp256k1_bindings` | 3 | 1 |
| `ActionExtensionKit` | 2 | 1 |
| `Bodega` | 2 | 2 |
| `BrowserDrop` | 2 | 1 |
| `CFNetwork` | 2 | 1 |
| `Clocks` | 2 | 1 |
| `CoreServices` | 2 | 2 |
| `CoreTransferable` | 2 | 2 |
| `CrashReporter` | 2 | 1 |
| `DependenciesTestSupport` | 2 | 1 |
| `DeviceKit` | 2 | 1 |
| `Differentiator` | 2 | 1 |
| `Dip` | 2 | 1 |
| `EnvironmentOverrides` | 2 | 1 |
| `ExperimentationTestHelpers` | 2 | 1 |
| `FLAnimatedImage` | 2 | 1 |
| `Fingerprint` | 2 | 1 |
| `Fuzi` | 2 | 1 |
| `GameController` | 2 | 2 |
| `MJRefresh` | 2 | 1 |
| `Mantis` | 2 | 1 |
| `MapKit` | 2 | 2 |
| `Mlem` | 2 | 1 |
| `OpenGraph` | 2 | 1 |
| `RSCoreResources` | 2 | 1 |
| `SPStorkController` | 2 | 1 |
| `SegmentBrazeUI` | 2 | 1 |
| `Settings` | 2 | 1 |
| `Statsig` | 2 | 1 |
| `StringsScriptCore` | 2 | 1 |
| `TLPhotoPicker` | 2 | 1 |
| `TagListView` | 2 | 1 |
| `UITextView_Placeholder` | 2 | 1 |
| `UnifiedSearchKit` | 2 | 1 |
| `UserNotificationsUI` | 2 | 2 |
| `ViewRow` | 2 | 1 |
| `VoiceBoostN` | 2 | 1 |
| `WishKit` | 2 | 1 |
| `secp256k1_implementation` | 2 | 1 |
| `AEXML` | 1 | 1 |
| `Accounts` | 1 | 1 |
| `AdSupport` | 1 | 1 |
| `Agrume` | 1 | 1 |
| `AudioUnit` | 1 | 1 |
| `AutomatticEncryptedLogs` | 1 | 1 |
| `AutomatticTracksEvents` | 1 | 1 |
| `AutomatticTracksModel` | 1 | 1 |
| `Bark` | 1 | 1 |
| `BrazeKit` | 1 | 1 |
| `BrazeUI` | 1 | 1 |
| `ButtonKit` | 1 | 1 |
| `CollectionConcurrencyKit` | 1 | 1 |
| `Compression` | 1 | 1 |
| `ContactsUI` | 1 | 1 |
| `CoreAudioTypes` | 1 | 1 |
| `CoreText` | 1 | 1 |
| `Crypto` | 1 | 1 |
| `Danger` | 1 | 1 |
| `DangerSwiftCoverage` | 1 | 1 |
| `DefaultsKit` | 1 | 1 |
| `DeferredMac` | 1 | 1 |
| `DequeModule` | 1 | 1 |
| `Dispatch` | 1 | 1 |
| `EventHorizonSDK` | 1 | 1 |
| `ExtensionFoundation` | 1 | 1 |
| `FBSDKShareKit` | 1 | 1 |
| `FacebookLogin` | 1 | 1 |
| `FileProviderUI` | 1 | 1 |
| `FoundationNetworking` | 1 | 1 |
| `Fuse` | 1 | 1 |
| `Gifu` | 1 | 1 |
| `GoogleSignIn` | 1 | 1 |
| `Gzip` | 1 | 1 |
| `HTMLString` | 1 | 1 |
| `IDZSwiftCommonCrypto` | 1 | 1 |
| `IQKeyboardManagerSwift` | 1 | 1 |
| `IQKeyboardToolbarManager` | 1 | 1 |
| `ImageViewer_swift` | 1 | 1 |
| `KIF` | 1 | 1 |
| `KingfisherWebP` | 1 | 1 |
| `Licenses` | 1 | 1 |
| `LightChart` | 1 | 1 |
| `Lists` | 1 | 1 |
| `MNAVChapters` | 1 | 1 |
| `MachO` | 1 | 1 |
| `Markdown` | 1 | 1 |
| `MarqueeLabel` | 1 | 1 |
| `Mastodon` | 1 | 1 |
| `MercariQRScanner` | 1 | 1 |
| `MetricKit` | 1 | 1 |
| `NextcloudKitUI` | 1 | 1 |
| `NukeVideo` | 1 | 1 |
| `ObjectMapper` | 1 | 1 |
| `OpenSSL` | 1 | 1 |
| `PopupView` | 1 | 1 |
| `PostHog` | 1 | 1 |
| `QRCodeReader` | 1 | 1 |
| `QuickLookThumbnailing` | 1 | 1 |
| `RNCryptor` | 1 | 1 |
| `RSCoreObjC` | 1 | 1 |
| `RxRelay` | 1 | 1 |
| `SFSafeSymbols` | 1 | 1 |
| `SPAlert` | 1 | 1 |
| `SessionExporter` | 1 | 1 |
| `Sparkle` | 1 | 1 |
| `StoreKitTest` | 1 | 1 |
| `StringsScriptTests` | 1 | 1 |
| `Swift` | 1 | 1 |
| `SwiftRichString` | 1 | 1 |
| `SwiftSubtitles` | 1 | 1 |
| `Swifter` | 1 | 1 |
| `SwiftyCrop` | 1 | 1 |
| `Swime` | 1 | 1 |
| `SwipeCell` | 1 | 1 |
| `Tagged` | 1 | 1 |
| `TelemetryDeck` | 1 | 1 |
| `Tidemark` | 1 | 1 |
| `TwitterMeta` | 1 | 1 |
| `UIDeviceIdentifier` | 1 | 1 |
| `Vision` | 1 | 1 |
| `WrappingHStack` | 1 | 1 |
| `XCGLogger` | 1 | 1 |
| `Zip` | 1 | 1 |

## Type references

The 300 most referenced of 6342 types.

| Type | References | Apps |
|---|---:|---:|
| `String` | 54617 | 20 |
| `Bool` | 23185 | 20 |
| `XCTAssertEqual` | 19857 | 14 |
| `Int` | 13243 | 20 |
| `View` | 9521 | 20 |
| `URL` | 7796 | 20 |
| `CGFloat` | 6882 | 19 |
| `MainActor` | 6835 | 17 |
| `Text` | 5591 | 20 |
| `Void` | 4760 | 20 |
| `Data` | 4696 | 18 |
| `Date` | 4502 | 18 |
| `Never` | 4404 | 17 |
| `GraphAPI` | 4246 | 1 |
| `Color` | 3982 | 19 |
| `XCTAssertTrue` | 3975 | 11 |
| `Task` | 3809 | 17 |
| `L10n` | 3402 | 1 |
| `Sendable` | 3351 | 17 |
| `UIColor` | 3131 | 17 |
| `Signal` | 3091 | 1 |
| `NSLocalizedString` | 3058 | 11 |
| `Double` | 2998 | 19 |
| `UIView` | 2843 | 16 |
| `State` | 2810 | 19 |
| `UIImage` | 2562 | 17 |
| `Set` | 2527 | 19 |
| `DataDict` | 2480 | 1 |
| `XCTUnwrap` | 2461 | 8 |
| `Button` | 2371 | 20 |
| `SwiftProtobuf` | 2354 | 1 |
| `VStack` | 2349 | 20 |
| `UInt8` | 2276 | 15 |
| `XCTAssertFalse` | 2182 | 11 |
| `Int32` | 2121 | 9 |
| `Image` | 2104 | 20 |
| `Environment` | 2021 | 16 |
| `NotificationCenter` | 1976 | 16 |
| `HStack` | 1924 | 20 |
| `TimeInterval` | 1913 | 18 |
| `XCTAssertNil` | 1912 | 10 |
| `UserDefaults` | 1795 | 15 |
| `IBOutlet` | 1752 | 9 |
| `Spacer` | 1623 | 20 |
| `Hashable` | 1620 | 18 |
| `MZLocalizedString` | 1604 | 1 |
| `IndexPath` | 1592 | 11 |
| `Error` | 1589 | 19 |
| `DispatchQueue` | 1588 | 18 |
| `ViewBuilder` | 1549 | 19 |
| `GleanMetrics` | 1523 | 1 |
| `UInt64` | 1517 | 15 |
| `Codable` | 1516 | 18 |
| `UILabel` | 1496 | 12 |
| `UITableView` | 1495 | 11 |
| `GraphAPI.Objects` | 1490 | 1 |
| `Test` | 1486 | 11 |
| `CGRect` | 1483 | 20 |
| `RustBuffer` | 1472 | 1 |
| `NSLayoutConstraint` | 1461 | 9 |
| `CGSize` | 1459 | 18 |
| `ObjectIdentifier` | 1452 | 10 |
| `XCTFail` | 1436 | 11 |
| `Int64` | 1417 | 16 |
| `ApolloAPI` | 1416 | 1 |
| `XCTestCase` | 1377 | 16 |
| `UIViewController` | 1363 | 17 |
| `Equatable` | 1319 | 19 |
| `NSAttributedString` | 1275 | 12 |
| `Binding` | 1268 | 20 |
| `FileManager` | 1232 | 16 |
| `TestObserver` | 1191 | 1 |
| `UUID` | 1155 | 19 |
| `UIApplication` | 1135 | 18 |
| `Published` | 1121 | 12 |
| `Data.Index` | 1069 | 1 |
| `XCTAssertNotNil` | 1069 | 10 |
| `CGPoint` | 1054 | 19 |
| `UIFont` | 1051 | 15 |
| `CodingKey` | 1031 | 13 |
| `ForEach` | 994 | 20 |
| `UIButton` | 979 | 10 |
| `Array` | 956 | 19 |
| `NSCoder` | 899 | 15 |
| `UIStackView` | 867 | 7 |
| `AnyObject` | 854 | 15 |
| `Float` | 840 | 13 |
| `NSPredicate` | 826 | 12 |
| `URLRequest` | 823 | 15 |
| `UITableViewCell` | 806 | 10 |
| `Notification` | 784 | 14 |
| `UIImageView` | 735 | 10 |
| `SignalProducer` | 695 | 1 |
| `ZStack` | 693 | 18 |
| `XCTAssert` | 692 | 8 |
| `Bundle` | 681 | 18 |
| `Label` | 673 | 15 |
| `MutableProperty` | 654 | 1 |
| `Int8` | 652 | 8 |
| `ThemeColor` | 639 | 1 |
| `ApolloAPI.ParentType` | 628 | 1 |
| `RoundedRectangle` | 608 | 17 |
| `GraphQLEnum` | 603 | 1 |
| `GraphAPI.SelectionSet` | 580 | 1 |
| `Decodable` | 563 | 16 |
| `NSError` | 548 | 14 |
| `UInt32` | 544 | 13 |
| `Mock` | 539 | 1 |
| `Result` | 539 | 15 |
| `URLSession` | 536 | 14 |
| `Locale` | 535 | 15 |
| `UIBarButtonItem` | 533 | 10 |
| `Calendar` | 527 | 16 |
| `NSString` | 527 | 15 |
| `Section` | 523 | 17 |
| `UICollectionView` | 509 | 9 |
| `UIAlertAction` | 507 | 10 |
| `WKWebView` | 487 | 11 |
| `URLQueryItem` | 486 | 13 |
| `XCUIElement` | 484 | 6 |
| `UINavigationController` | 477 | 15 |
| `GraphAPI.ID` | 476 | 1 |
| `EnvironmentObject` | 473 | 6 |
| `PreviewProvider` | 472 | 14 |
| `Lens` | 471 | 1 |
| `Field` | 468 | 1 |
| `XCTestExpectation` | 461 | 7 |
| `IBAction` | 443 | 8 |
| `Rectangle` | 437 | 14 |
| `NSAttributedString.Key` | 436 | 11 |
| `JSONDecoder` | 435 | 16 |
| `UIAlertController` | 432 | 11 |
| `Group` | 423 | 17 |
| `NSRange` | 422 | 14 |
| `Identifiable` | 420 | 19 |
| `ObservedObject` | 416 | 12 |
| `NSObject` | 413 | 18 |
| `UIAction` | 402 | 9 |
| `ApolloAPI.Selection` | 383 | 1 |
| `Context` | 383 | 16 |
| `CaseIterable` | 370 | 16 |
| `ScrollView` | 364 | 19 |
| `Font` | 357 | 13 |
| `GraphQLNullable` | 349 | 1 |
| `Toggle` | 344 | 14 |
| `SwiftProtobuf.Google_Protobuf_BoolValue` | 342 | 1 |
| `UIEdgeInsets` | 342 | 13 |
| `ProgressView` | 340 | 18 |
| `RustCallStatus` | 340 | 1 |
| `AnyPublisher` | 336 | 11 |
| `HTTPURLResponse` | 335 | 14 |
| `NextcloudKit` | 334 | 1 |
| `ToolbarItem` | 334 | 19 |
| `UnsafeMutablePointer` | 334 | 10 |
| `Observable` | 332 | 13 |
| `UIScrollView` | 330 | 12 |
| `NKError` | 329 | 1 |
| `EmptyView` | 327 | 17 |
| `NSManaged` | 326 | 4 |
| `UInt` | 326 | 12 |
| `AttributedString` | 316 | 15 |
| `ObservableObject` | 316 | 13 |
| `NSFetchRequest` | 311 | 4 |
| `NavigationLink` | 308 | 16 |
| `URLComponents` | 308 | 17 |
| `FragmentContainer` | 301 | 1 |
| `GraphAPI.CurrencyCode` | 301 | 1 |
| `Circle` | 299 | 14 |
| `GeometryReader` | 297 | 14 |
| `Notification.Name` | 297 | 12 |
| `SwiftProtobuf.Google_Protobuf_Int32Value` | 297 | 1 |
| `LocalizedStringKey` | 294 | 12 |
| `XCUIApplication` | 294 | 12 |
| `UIDevice` | 286 | 15 |
| `UITextField` | 285 | 11 |
| `TIMEOUT` | 283 | 1 |
| `AppStorage` | 280 | 9 |
| `NSNumber` | 274 | 13 |
| `AnyView` | 268 | 12 |
| `UTType` | 266 | 14 |
| `StaticString` | 265 | 9 |
| `NSMutableAttributedString` | 264 | 10 |
| `UIMenu` | 261 | 8 |
| `ApolloAPI.Object` | 259 | 1 |
| `Transaction` | 259 | 9 |
| `DateFormatter` | 250 | 13 |
| `AnyCancellable` | 247 | 10 |
| `NewTabScreen` | 247 | 1 |
| `ForeignBytes` | 245 | 1 |
| `NavigationStack` | 243 | 19 |
| `UITextView` | 237 | 11 |
| `JSONSerialization` | 234 | 13 |
| `StateObject` | 231 | 11 |
| `LinearGradient` | 230 | 15 |
| `UIHostingController` | 230 | 15 |
| `EventMetricType` | 229 | 1 |
| `CGAffineTransform` | 228 | 12 |
| `Thread` | 228 | 10 |
| `Content` | 227 | 16 |
| `Swift` | 227 | 14 |
| `LocalizedStringResource` | 225 | 12 |
| `GraphAPI.Objects.Money` | 224 | 1 |
| `UIPasteboard` | 224 | 15 |
| `ViewModifier` | 220 | 16 |
| `UITraitCollection` | 216 | 14 |
| `EdgeInsets` | 214 | 14 |
| `GraphAPI.DateTime` | 214 | 1 |
| `EnvironmentValues` | 211 | 14 |
| `XCTAssertNotEqual` | 202 | 9 |
| `Decoder` | 201 | 13 |
| `Divider` | 201 | 16 |
| `Logger` | 201 | 12 |
| `Dependency` | 195 | 5 |
| `NSManagedObjectContext` | 192 | 4 |
| `Column` | 191 | 2 |
| `Persisted` | 191 | 2 |
| `UITapGestureRecognizer` | 190 | 11 |
| `URLError` | 190 | 11 |
| `Log` | 186 | 1 |
| `SwiftProtobuf.Google_Protobuf_StringValue` | 186 | 1 |
| `UIFontMetrics` | 185 | 9 |
| `NSNotification` | 184 | 7 |
| `SwiftProtobuf._ProtoNameProviding` | 181 | 1 |
| `SwiftProtobuf.Decoder` | 180 | 1 |
| `SwiftProtobuf.Message` | 180 | 1 |
| `SwiftProtobuf.UnknownStorage` | 180 | 1 |
| `SwiftProtobuf.Visitor` | 180 | 1 |
| `SwiftProtobuf._MessageImplementationBase` | 180 | 1 |
| `UIAccessibility` | 180 | 9 |
| `UIWindowScene` | 178 | 14 |
| `JSONEncoder` | 176 | 15 |
| `SwiftType` | 175 | 1 |
| `Capsule` | 171 | 14 |
| `Hasher` | 171 | 13 |
| `UICollectionViewCell` | 171 | 8 |
| `Element` | 170 | 14 |
| `GraphAPITestMocks` | 169 | 1 |
| `BrowserTab` | 167 | 1 |
| `Color.PrimaryText` | 167 | 1 |
| `URLResponse` | 167 | 12 |
| `Swift.Error` | 166 | 9 |
| `UIResponder` | 166 | 16 |
| `Timer` | 165 | 12 |
| `XCTSkip` | 164 | 4 |
| `List` | 163 | 17 |
| `NKTypeClassFile` | 163 | 1 |
| `NSNotification.Name` | 163 | 6 |
| `Picker` | 162 | 14 |
| `AnyHashable` | 159 | 12 |
| `ObservationIgnored` | 156 | 10 |
| `UINib` | 156 | 7 |
| `UnsafeBufferPointer` | 156 | 7 |
| `UITableViewCell.CellStyle` | 153 | 7 |
| `UTF8` | 152 | 6 |
| `TextField` | 150 | 17 |
| `Suite` | 149 | 8 |
| `CharacterSet` | 147 | 13 |
| `Dictionary` | 145 | 15 |
| `UIKeyCommand` | 144 | 5 |
| `UIWindow` | 144 | 13 |
| `RunLoop` | 143 | 11 |
| `NSLock` | 142 | 8 |
| `CKRecord` | 141 | 2 |
| `Form` | 141 | 16 |
| `Gradient` | 141 | 10 |
| `Publishers` | 141 | 9 |
| `UIActivity` | 141 | 12 |
| `UIGestureRecognizer` | 141 | 12 |
| `FfiType` | 140 | 1 |
| `UISwitch` | 140 | 8 |
| `UIControl` | 139 | 9 |
| `Color.SubtitleText` | 137 | 1 |
| `UIScreen` | 137 | 13 |
| `NSDictionary` | 136 | 12 |
| `NSRect` | 136 | 1 |
| `SwiftProtobuf.Google_Protobuf_Int64Value` | 136 | 1 |
| `UIActivityViewController` | 131 | 14 |
| `ArraySlice` | 130 | 5 |
| `MockObject` | 130 | 1 |
| `UIScene` | 129 | 13 |
| `Encodable` | 128 | 11 |
| `LocalizedError` | 128 | 13 |
| `UIActivityIndicatorView` | 127 | 9 |
| `UIContentSizeCategory` | 127 | 5 |
| `WKNavigation` | 126 | 8 |
| `FxNimbus` | 125 | 1 |
| `UITableViewDelegate` | 125 | 8 |
| `URLSessionTask` | 125 | 9 |
| `CMTime` | 124 | 9 |
| `Menu` | 124 | 13 |
| `DateComponents` | 121 | 12 |
| `NSSortDescriptor` | 121 | 7 |
| `ProcessInfo` | 121 | 15 |
| `CommonMetricData` | 119 | 1 |
| `Category` | 118 | 1 |
| `Int16` | 118 | 5 |
| `UIActivity.ActivityType` | 118 | 9 |
| `XCTContext` | 118 | 1 |
| `AVAudioSession` | 116 | 10 |
| `UIBezierPath` | 116 | 9 |

## Member references

The 300 most referenced of 66068 members.

| Member | References | Apps | Apps declaring a member of that name |
|---|---:|---:|---:|
| `XCTAssertEqual.init(_:_:)` | 17428 | 14 | 0 |
| `.count` | 6981 | 20 | 14 |
| `.id` | 5931 | 19 | 19 |
| `.isEmpty` | 5334 | 20 | 9 |
| `.vm` | 5302 | 1 | 1 |
| `.inputs` | 4810 | 1 | 1 |
| `Text.init(_:)` | 4523 | 20 | 0 |
| `.rawValue` | 4367 | 18 | 11 |
| `.append(_:)` | 3924 | 20 | 5 |
| `.map()` | 3444 | 19 | 1 |
| `.title` | 3406 | 19 | 19 |
| `.assertValues(_:)` | 3343 | 1 | 0 |
| `.first` | 3309 | 20 | 9 |
| `XCTAssertTrue.init(_:)` | 3225 | 11 | 0 |
| `.constraint(equalTo:)` | 3172 | 12 | 0 |
| `.value` | 3052 | 20 | 18 |
| `.padding(_:_:)` | 3010 | 18 | 0 |
| `.uuid` | 2928 | 8 | 8 |
| `URL.init(string:)` | 2865 | 20 | 0 |
| `.contains(_:)` | 2785 | 19 | 5 |
| `.font(_:)` | 2756 | 20 | 2 |
| `NSLocalizedString.init(_:comment:)` | 2728 | 9 | 0 |
| `.text` | 2669 | 16 | 14 |
| `.url` | 2553 | 17 | 16 |
| `Task.init()` | 2476 | 17 | 0 |
| `.height` | 2442 | 20 | 15 |
| `.view` | 2419 | 17 | 8 |
| `.width` | 2387 | 19 | 14 |
| `.viewModel` | 2349 | 8 | 11 |
| `XCTUnwrap.init(_:)` | 2347 | 8 | 0 |
| `.name` | 2259 | 20 | 20 |
| `.outputs` | 2234 | 2 | 1 |
| `.foregroundStyle(_:)` | 2226 | 18 | 0 |
| `XCTAssertEqual.init(_:_:_:)` | 2173 | 8 | 0 |
| `.leading` | 2167 | 20 | 5 |
| `.account` | 2108 | 14 | 15 |
| `.leadingAnchor` | 1975 | 9 | 0 |
| `.trailingAnchor` | 1942 | 9 | 0 |
| `XCTAssertFalse.init(_:)` | 1843 | 11 | 0 |
| `.map(_:)` | 1817 | 19 | 5 |
| `.topAnchor` | 1812 | 11 | 0 |
| `.top` | 1800 | 19 | 6 |
| `.bottomAnchor` | 1787 | 11 | 1 |
| `.size` | 1733 | 20 | 14 |
| `.backgroundColor` | 1708 | 17 | 13 |
| `.assertDidNotEmitValue()` | 1698 | 1 | 0 |
| `NotificationCenter.default` | 1691 | 16 | 0 |
| `.state` | 1670 | 17 | 17 |
| `.foregroundColor(_:)` | 1667 | 16 | 1 |
| `XCTAssertNil.init(_:)` | 1653 | 10 | 0 |
| `.infinity` | 1612 | 20 | 1 |
| `.zero` | 1609 | 19 | 2 |
| `MZLocalizedString.init(key:tableName:value:comment:)` | 1604 | 1 | 0 |
| `.colors` | 1602 | 8 | 5 |
| `.horizontal` | 1566 | 18 | 4 |
| `.frame` | 1541 | 17 | 6 |
| `.image` | 1527 | 17 | 17 |
| `Date.init()` | 1489 | 17 | 0 |
| `Spacer.init()` | 1488 | 19 | 0 |
| `.buttons` | 1487 | 10 | 6 |
| `.isHidden` | 1470 | 15 | 3 |
| `.constraint(equalTo:constant:)` | 1466 | 8 | 0 |
| `ObjectIdentifier.init(_:)` | 1435 | 9 | 0 |
| `Int.init(_:)` | 1418 | 19 | 0 |
| `.bottom` | 1408 | 20 | 4 |
| `.delegate` | 1405 | 17 | 10 |
| `.template` | 1368 | 11 | 3 |
| `XCTFail.init(_:)` | 1291 | 11 | 0 |
| `DispatchQueue.main` | 1289 | 18 | 0 |
| `.viewDidLoad()` | 1277 | 14 | 1 |
| `.filter()` | 1254 | 18 | 0 |
| `.font` | 1254 | 15 | 12 |
| `.success(_:)` | 1245 | 18 | 6 |
| `UserDefaults.standard` | 1230 | 15 | 0 |
| `.body` | 1217 | 18 | 20 |
| `.observer` | 1201 | 4 | 7 |
| `.observe(_:)` | 1199 | 8 | 2 |
| `.layer` | 1192 | 12 | 4 |
| `.center` | 1191 | 19 | 4 |
| `TestObserver.init()` | 1191 | 1 | 0 |
| `.utf8` | 1177 | 17 | 1 |
| `FileManager.default` | 1162 | 16 | 0 |
| `.none` | 1158 | 20 | 13 |
| `.XCTestDefaultUUID` | 1115 | 1 | 1 |
| `.logger` | 1106 | 9 | 12 |
| `.background(_:)` | 1103 | 19 | 1 |
| `.opacity(_:)` | 1101 | 17 | 2 |
| `.frame(width:height:)` | 1095 | 17 | 0 |
| `.scheduler` | 1093 | 1 | 1 |
| `.padding(_:)` | 1081 | 18 | 0 |
| `.addSubview(_:)` | 1077 | 15 | 0 |
| `.absoluteString` | 1060 | 15 | 1 |
| `.relativePath` | 1059 | 5 | 2 |
| `.last` | 1029 | 20 | 4 |
| `.error` | 1025 | 15 | 13 |
| `.dataSource` | 1017 | 10 | 9 |
| `.field(_:_:)` | 1016 | 2 | 1 |
| `Button.init()` | 1007 | 17 | 0 |
| `.waitAndTap()` | 999 | 1 | 0 |
| `Image.init(systemName:)` | 999 | 19 | 0 |
| `.compactMap()` | 987 | 17 | 0 |
| `.path` | 987 | 17 | 16 |
| `.pubkey` | 986 | 2 | 2 |
| `String.init(_:)` | 986 | 20 | 0 |
| `.translatesAutoresizingMaskIntoConstraints` | 985 | 14 | 0 |
| `.type` | 982 | 15 | 15 |
| `Int32.init(_:)` | 977 | 7 | 0 |
| `.uiColor()` | 972 | 1 | 1 |
| `.vertical` | 966 | 17 | 6 |
| `.signal` | 962 | 3 | 2 |
| `HStack.init()` | 962 | 19 | 0 |
| `.async()` | 944 | 17 | 0 |
| `.build()` | 940 | 3 | 3 |
| `.localized` | 912 | 6 | 6 |
| `.appendingPathComponent(_:)` | 911 | 15 | 0 |
| `NSLayoutConstraint.activate(_:)` | 905 | 9 | 0 |
| `.textColor` | 895 | 14 | 11 |
| `.assertValueCount(_:)` | 891 | 1 | 0 |
| `.success` | 888 | 17 | 12 |
| `.windowUUID` | 881 | 1 | 1 |
| `.prefs` | 867 | 1 | 1 |
| `.addMessage(_:)` | 863 | 1 | 0 |
| `XCTAssertNotNil.init(_:)` | 862 | 10 | 0 |
| `.localizedDescription` | 859 | 19 | 5 |
| `.tintColor` | 858 | 15 | 7 |
| `.forEach()` | 853 | 18 | 0 |
| `.bounds` | 849 | 17 | 5 |
| `.tableView` | 843 | 10 | 10 |
| `.init()` | 818 | 18 | 20 |
| `.buttonStyle(_:)` | 811 | 17 | 0 |
| `.status` | 808 | 12 | 13 |
| `.set(_:forKey:)` | 802 | 15 | 4 |
| `UUID.init()` | 802 | 19 | 0 |
| `.setUp()` | 800 | 9 | 5 |
| `.clear` | 789 | 17 | 6 |
| `CGSize.init(width:height:)` | 788 | 17 | 0 |
| `.element(in:)` | 777 | 1 | 1 |
| `.content` | 774 | 19 | 19 |
| `.staticTexts` | 771 | 7 | 0 |
| `.cells` | 758 | 4 | 0 |
| `.fulfill()` | 758 | 10 | 1 |
| `CGPoint.init(x:y:)` | 758 | 18 | 0 |
| `.medium` | 757 | 17 | 9 |
| `.constraint(equalToConstant:)` | 748 | 7 | 0 |
| `.log(_:level:category:)` | 742 | 1 | 0 |
| `.observeValues()` | 742 | 1 | 0 |
| `VStack.init(spacing:)` | 741 | 17 | 0 |
| `.data` | 739 | 14 | 12 |
| `.description` | 739 | 16 | 16 |
| `XCTAssertTrue.init(_:_:)` | 736 | 8 | 0 |
| `.assertValues(_:_:)` | 733 | 1 | 0 |
| `.failure(_:)` | 727 | 17 | 6 |
| `.normal` | 710 | 11 | 4 |
| `CGFloat.init(_:)` | 705 | 17 | 0 |
| `UIImage.init(named:)` | 703 | 11 | 0 |
| `VStack.init(alignment:spacing:)` | 702 | 18 | 0 |
| `.label` | 700 | 17 | 13 |
| `._fieldData` | 690 | 1 | 0 |
| `Double.init(_:)` | 686 | 19 | 0 |
| `.secondary` | 673 | 15 | 9 |
| `.insert(_:)` | 671 | 18 | 3 |
| `.heightAnchor` | 664 | 9 | 0 |
| `.semibold` | 662 | 16 | 0 |
| `.sut` | 662 | 1 | 6 |
| `.first(where:)` | 661 | 18 | 1 |
| `.items` | 659 | 14 | 14 |
| `.trailing` | 659 | 17 | 6 |
| `.cancel()` | 655 | 16 | 12 |
| `.enabled` | 653 | 12 | 10 |
| `Array.init(_:)` | 653 | 19 | 0 |
| `.row` | 649 | 11 | 4 |
| `MutableProperty.init(_:)` | 648 | 1 | 0 |
| `UIApplication.shared` | 648 | 17 | 0 |
| `Set.init(_:)` | 644 | 17 | 0 |
| `.advance()` | 639 | 1 | 1 |
| `.configure(with:)` | 639 | 4 | 4 |
| `.alpha` | 635 | 11 | 3 |
| `HStack.init(spacing:)` | 634 | 18 | 0 |
| `.white` | 631 | 19 | 5 |
| `.stats` | 628 | 5 | 5 |
| `.init(_dataDict:)` | 626 | 1 | 1 |
| `DataDict.init(data:fulfilledFragments:)` | 626 | 1 | 0 |
| `Color.init(_:)` | 619 | 16 | 0 |
| `.frame(height:)` | 618 | 17 | 0 |
| `.hidden` | 618 | 17 | 8 |
| `.decodeSingularMessageField(value:)` | 613 | 1 | 0 |
| `.visitSingularMessageField(value:fieldNumber:)` | 613 | 1 | 0 |
| `ForEach.init(_:id:)` | 610 | 19 | 0 |
| `.uuidString` | 609 | 18 | 1 |
| `.resizable()` | 608 | 18 | 0 |
| `.widthAnchor` | 607 | 9 | 0 |
| `.decodeIfPresent(_:forKey:)` | 606 | 9 | 0 |
| `.identifier` | 605 | 15 | 11 |
| `.tearDown()` | 604 | 10 | 5 |
| `.isActive` | 602 | 16 | 9 |
| `.ocId` | 593 | 1 | 1 |
| `.goto(_:)` | 592 | 1 | 0 |
| `VStack.init()` | 592 | 16 | 0 |
| `.cornerRadius` | 585 | 15 | 14 |
| `.addObserver(_:selector:name:object:)` | 584 | 10 | 1 |
| `.color` | 578 | 11 | 14 |
| `.action` | 577 | 14 | 14 |
| `.lineLimit(_:)` | 574 | 16 | 0 |
| `.tables` | 572 | 1 | 0 |
| `.regular` | 570 | 17 | 8 |
| `.subheadline` | 565 | 16 | 4 |
| `.duration` | 563 | 15 | 16 |
| `.skipNil()` | 558 | 1 | 0 |
| `.frame(maxWidth:)` | 555 | 19 | 0 |
| `.category` | 552 | 7 | 9 |
| `.default` | 552 | 17 | 11 |
| `.tap()` | 552 | 10 | 2 |
| `.string` | 550 | 16 | 7 |
| `.settings` | 549 | 12 | 12 |
| `.isEnabled` | 543 | 15 | 11 |
| `.titleLabel` | 543 | 8 | 9 |
| `.y` | 542 | 17 | 4 |
| `.timeIntervalSince1970` | 541 | 17 | 1 |
| `.combine(_:)` | 532 | 13 | 0 |
| `.onAppear()` | 532 | 18 | 3 |
| `.onChange(of:)` | 530 | 18 | 0 |
| `.amount` | 525 | 5 | 6 |
| `Data.init(_:)` | 524 | 16 | 0 |
| `.host` | 522 | 17 | 11 |
| `Text.init(_:comment:)` | 520 | 4 | 0 |
| `Set.init()` | 515 | 15 | 0 |
| `.init(_:)` | 513 | 15 | 17 |
| `.multilineTextAlignment(_:)` | 512 | 19 | 0 |
| `CGRect.init(x:y:width:height:)` | 512 | 18 | 0 |
| `Image.init(_:)` | 512 | 14 | 0 |
| `.fill(_:)` | 511 | 18 | 1 |
| `String.init(describing:)` | 511 | 16 | 0 |
| `ZStack.init()` | 508 | 17 | 0 |
| `.footnote` | 507 | 18 | 5 |
| `.uniffiCloneHandle()` | 501 | 1 | 1 |
| `.observeForUI()` | 493 | 1 | 0 |
| `RoundedRectangle.init(cornerRadius:)` | 493 | 15 | 0 |
| `.flatMap()` | 489 | 14 | 0 |
| `.day` | 488 | 14 | 7 |
| `.plain` | 484 | 15 | 3 |
| `.personalization` | 483 | 1 | 1 |
| `.replacingOccurrences(of:with:)` | 483 | 15 | 0 |
| `.events` | 482 | 9 | 10 |
| `.tabs` | 482 | 5 | 6 |
| `.code` | 480 | 16 | 14 |
| `.reloadData()` | 479 | 10 | 3 |
| `.numberOfLines` | 478 | 9 | 1 |
| `.webView` | 472 | 5 | 7 |
| `.location` | 471 | 14 | 9 |
| `.cgColor` | 469 | 13 | 0 |
| `String.init(format:_:)` | 469 | 15 | 0 |
| `XCTAssert.init(_:)` | 464 | 8 | 0 |
| `.currencyCode` | 463 | 2 | 2 |
| `.decode(_:from:)` | 463 | 16 | 2 |
| `.lowercased()` | 463 | 18 | 0 |
| `Label.init(_:systemImage:)` | 463 | 15 | 0 |
| `.accessibilityIdentifier` | 461 | 5 | 2 |
| `Button.init(_:)` | 458 | 18 | 0 |
| `.style` | 457 | 11 | 11 |
| `.dispatch(_:)` | 456 | 2 | 1 |
| `.section` | 454 | 7 | 3 |
| `.serverUrl` | 452 | 2 | 2 |
| `.padding()` | 449 | 18 | 1 |
| `.black` | 445 | 16 | 6 |
| `.values` | 445 | 16 | 8 |
| `.domain` | 444 | 14 | 7 |
| `.addAction(_:)` | 443 | 10 | 1 |
| `.light` | 443 | 17 | 7 |
| `.tint(_:)` | 443 | 17 | 1 |
| `.accessibilityLabel(_:)` | 440 | 14 | 0 |
| `.profile` | 440 | 8 | 8 |
| `.x` | 440 | 16 | 6 |
| `.firstMatch` | 438 | 9 | 0 |
| `.error(_:)` | 437 | 16 | 10 |
| `Rectangle.init()` | 437 | 14 | 0 |
| `.adjustsFontForContentSizeCategory` | 435 | 9 | 0 |
| `.removeAll()` | 435 | 18 | 6 |
| `.actionType` | 433 | 2 | 2 |
| `.constant` | 430 | 7 | 1 |
| `.author` | 429 | 9 | 9 |
| `.date` | 427 | 16 | 15 |
| `.all` | 426 | 17 | 14 |
| `XCTestExpectation.init(description:)` | 426 | 7 | 0 |
| `.properties` | 423 | 6 | 4 |
| `.store(in:)` | 422 | 9 | 2 |
| `Group.init()` | 421 | 17 | 0 |
| `.exists` | 420 | 9 | 3 |
| `.fontWeight(_:)` | 420 | 14 | 0 |
| `.hasPrefix(_:)` | 420 | 15 | 0 |
| `.offset` | 420 | 13 | 10 |
| `.legacyReducer(_:_:)` | 417 | 1 | 0 |
| `.nowAt(_:)` | 417 | 1 | 0 |
| `.withLock()` | 416 | 11 | 0 |
| `.contentView` | 415 | 10 | 12 |
| `.init(frame:)` | 414 | 13 | 0 |
| `.addArrangedSubview(_:)` | 413 | 6 | 0 |
| `.cancel` | 413 | 17 | 10 |
| `.init(from:)` | 413 | 3 | 14 |
| `.layoutIfNeeded()` | 413 | 9 | 0 |
| `.warning` | 413 | 7 | 6 |

## Swift files not tallied

- `raivo-otp-ios-application/Raivo/ApplicationPrincipal.swift`: syntax errors
