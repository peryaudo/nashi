<!-- SPDX-License-Identifier: Apache-2.0 -->
# Property-list keys and entitlements

Apple's public names that a build tool or a host of iOS apps meets in an app's `Info.plist` and in its
entitlements: those Nashi reads and those it will need. Read 2026-12-24 from developer.apple.com, in own words.
That a name stands here does not say that Nashi supports it; the gaps files say what is missing.

**Pages.** Where a table gives no address, the page of a key is
`https://developer.apple.com/documentation/bundleresources/information-property-list/<name>`, with the name in
small letters. A key inside another one has its page below that of the outer key, as in
`.../information-property-list/cfbundleurltypes/cfbundleurlschemes`; the exceptions are marked. The page of an
entitlement is `https://developer.apple.com/documentation/bundleresources/entitlements/<name>`.

**Types.** S string, B Boolean, D dictionary, [S] array of strings, [D] array of dictionaries.

## Variants for a platform or a device

Source: https://developer.apple.com/documentation/bundleresources/managing-your-app-s-information-property-list

- A key may be written `<key>-<platform>~<device>`; either part may be missing. The value then holds for that
  platform or device only, as in `UISupportedInterfaceOrientations~ipad`.
- Platforms: `freebsd`, `hpux`, `iphoneos`, `linux`, `macos`, `solaris`, `tvos`, `visionos`, `watchos`, `windows`.
- Devices: `appletv`, `applevision`, `applewatch`, `iphone`, `ipad`, `mac`. The archived guide also has `ipod`.
- The most specific variant that fits is taken, and the plain key where none fits; an app is to give the plain key
  as well
  (https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/AboutInformationPropertyListFiles.html).
- A build setting `INFOPLIST_KEY_<key>` gives the value of a key when Xcode writes the file
  (`GENERATE_INFOPLIST_FILE`); `INFOPLIST_FILE` names a file of the project's own.

## The bundle

| Key | Type | Meaning |
| --- | --- | --- |
| `CFBundleIdentifier` | S | the bundle's unique identifier |
| `CFBundleName` | S | short name shown to users |
| `CFBundleDisplayName` | S | name shown on the Home Screen and used by Siri |
| `CFBundleExecutable` | S | file name of the executable |
| `CFBundlePackageType` | S | four letters: `APPL` app, `FMWK` framework, `BNDL` other bundle |
| `CFBundleVersion` | S | number of the build |
| `CFBundleShortVersionString` | S | number of the release |
| `CFBundleInfoDictionaryVersion` | S | version of the format of the file |
| `CFBundleDevelopmentRegion` | S | default language, as a language ID |
| `CFBundleLocalizations` | [S] | languages the app handles by itself |
| `CFBundleAllowMixedLocalizations` | B | texts of frameworks may come in another language than the app's |
| `MinimumOSVersion` | S | lowest version of the system |
| `LSRequiresIPhoneOS` | B | the app must run in iOS |
| `UIRequiredDeviceCapabilities` | [S] | features the device must have, see below; usually an array |
| `NSPrincipalClass` | S | name of the bundle's main class |

Values of `UIRequiredDeviceCapabilities`: `accelerometer`, `arkit`, `armv7`, `arm64`, `auto-focus-camera`,
`bluetooth-le`, `camera-flash`, `driverkit`, `front-facing-camera`, `gamekit`, `gps`, `gyroscope`, `healthkit`,
`iphone-performance-gaming-tier`, `iphone-ipad-minimum-performance-a12`, `location-services`, `magnetometer`,
`metal`, `microphone`, `nfc`, `opengles-1`, `opengles-2`, `opengles-3`, `peer-peer`, `sms`, `still-camera`,
`telephony`, `video-camera`, `wifi`.

## Orientation

| Key | Type | Meaning |
| --- | --- | --- |
| `UISupportedInterfaceOrientations` | [S] | orientations the app supports; variants by device are usual |
| `UIInterfaceOrientation` | S | orientation at launch |
| `UIPreferredDefaultInterfaceOrientation` | S | preferred first orientation of an iPhone or iPad app on visionOS |
| `UIRequiresFullScreen` | B | asks for the mode that keeps an iPad app out of multitasking; listed as deprecated |

The values of the first three:

| Value | The device, held upright for the app |
| --- | --- |
| `UIInterfaceOrientationPortrait` | front camera at the top |
| `UIInterfaceOrientationPortraitUpsideDown` | front camera at the bottom; view controllers ignore it on a device without a Home button |
| `UIInterfaceOrientationLandscapeLeft` | front camera on the right |
| `UIInterfaceOrientationLandscapeRight` | front camera on the left |

## Scenes

`UIApplicationSceneManifest` (D) describes the scenes of the app.

| Key inside it | Type | Meaning |
| --- | --- | --- |
| `UIApplicationSupportsMultipleScenes` | B | the app may have two or more scenes at once; with false UIKit makes one |
| `UISceneConfigurations` | D | configurations, by the role of the scene |

Roles, each an array of configurations: `UIWindowSceneSessionRoleApplication` (the device's own screen),
`UIWindowSceneSessionRoleExternalDisplayNonInteractive` and the older `UIWindowSceneSessionRoleExternalDisplay`
(a connected display). The page of `UISceneConfigurations` lists further roles for CarPlay and visionOS.

| Key of a configuration | Type | Meaning |
| --- | --- | --- |
| `UISceneConfigurationName` | S | the app's name for the configuration |
| `UISceneClassName` | S | class of the scene |
| `UISceneDelegateClassName` | S | class of the scene's delegate |
| `UISceneStoryboardFile` | S | storyboard with the first interface |

Their pages lie below
`.../uiapplicationscenemanifest/uisceneconfigurations/uiwindowscenesessionroleapplication/`.
`UIMainStoryboardFile` (S) names the main storyboard of the app.

## Launch screen

| Key | Type | Meaning |
| --- | --- | --- |
| `UILaunchScreen` | D | launch screen described without a storyboard |
| `UILaunchScreens` | D | several of them, chosen by the URL scheme that opened the app |
| `UILaunchStoryboardName` | S | storyboard of the launch screen |
| `UILaunchStoryboards` | D | several storyboards, chosen by URL scheme |

- In `UILaunchScreen`: `UIColorName` (S, color of the background), `UIImageName` (S), `UIImageRespectsSafeAreaInsets`
  (B), and `UINavigationBar`, `UITabBar`, `UIToolbar` (D each, the bar is shown; `UIImageName` in it replaces the bar).
- In `UILaunchScreens`: `UILaunchScreenDefinitions` ([D], the keys above and `UILaunchScreenIdentifier`, S),
  `UIURLToLaunchScreenAssociations` (D, from scheme to identifier), `UIDefaultLaunchScreen` (S).
- In `UILaunchStoryboards`: `UILaunchStoryboardDefinitions`, `UIURLToLaunchStoryboardAssociations`,
  `UIDefaultLaunchStoryboard`.

## Look, status bar, fonts and icons

| Key | Type | Meaning |
| --- | --- | --- |
| `UIUserInterfaceStyle` | S | `Automatic` follows the system and is the default; `Light` and `Dark` hold one style |
| `UIDesignRequiresCompatibility` | B | the app runs in a compatibility mode of the interface (iOS 26) |
| `NSAccentColorName` | S | color of the asset catalog that is the accent color |
| `UIViewGroupOpacity` | B | sublayers inherit the opacity of their superlayer |
| `UIViewEdgeAntialiasing` | B | layers off the pixel grid are drawn with smooth edges |
| `CADisableMinimumFrameDurationOnPhone` | B | higher frame rates than the default are allowed |
| `UIStatusBarStyle` | S | status bar at launch, values below |
| `UIStatusBarHidden` | B | the status bar is hidden at launch |
| `UIViewControllerBasedStatusBarAppearance` | B | true, the default: the current view controller decides; false: the application object does |
| `UIStatusBarTintParameters` | D | tint of the status bar |
| `UIAppFonts` | [S] | font files of the bundle to load, with their extension |
| `CFBundleIcons` | D | icons: `CFBundlePrimaryIcon` (D, with `CFBundleIconFiles`, [S]) and `CFBundleAlternateIcons` (D) |
| `CFBundleIconName` | S | the icon's name in the asset catalog |
| `CFBundleIconFiles` | [S] | file names of the icon |
| `UIApplicationSupportsIndirectInputEvents` | B | the app handles pointer and similar input |

Values of `UIStatusBarStyle`: `UIStatusBarStyleDefault`, `UIStatusBarStyleLightContent`,
`UIStatusBarStyleDarkContent`, `UIStatusBarStyleBlackTranslucent`, `UIStatusBarStyleBlackOpaque`.

## URLs, documents and activities

| Key | Type | Meaning |
| --- | --- | --- |
| `CFBundleURLTypes` | [D] | URL schemes the app opens |
| – `CFBundleURLSchemes` | [S] | the schemes |
| – `CFBundleURLName` | S | name of the entry |
| – `CFBundleURLIconFile` | S | icon file, without extension |
| – `CFBundleTypeRole` | S | `Editor`, `Viewer`, `Shell`, `QLGenerator` or `None` |
| `LSApplicationQueriesSchemes` | [S] | schemes the app may ask about with `canOpenURL(_:)`; one not listed is answered with false |
| `CFBundleDocumentTypes` | [D] | document types the app opens |
| – `CFBundleTypeName` | S | name of the type |
| – `CFBundleTypeRole` | S | as above |
| – `LSHandlerRank` | S | `Owner`, `Default`, `Alternate` or `None` |
| – `LSItemContentTypes` | [S] | the type identifiers |
| – `LSTypeIsPackage` | B | the document is a bundle |
| `UTExportedTypeDeclarations` | [D] | types the app defines |
| `UTImportedTypeDeclarations` | [D] | types the app knows but does not own |
| – `UTTypeIdentifier` | S | the identifier |
| – `UTTypeDescription` | S | description |
| – `UTTypeConformsTo` | [S] | types it conforms to |
| – `UTTypeTagSpecification` | D | equivalent identifiers of other kinds |
| `UIFileSharingEnabled` | B | the app shares its files |
| `LSSupportsOpeningDocumentsInPlace` | B | documents may be opened in place and not as a copy |
| `UISupportsDocumentBrowser` | B | the app is built on documents |
| `NSUserActivityTypes` | [S] | activity types the app continues |

`LSApplicationQueriesSchemes` has no page below the list of keys. Sources:
https://developer.apple.com/documentation/uikit/uiapplication/canopenurl(_:) and
https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/LaunchServicesKeys.html

## Running in the background, quick actions and extensions

| Key | Type | Meaning |
| --- | --- | --- |
| `UIBackgroundModes` | [S] | services that need the app to run in the background |
| `BGTaskSchedulerPermittedIdentifiers` | [S] | identifiers of the tasks the app may schedule |
| `UIApplicationExitsOnSuspend` | B | the app ends instead of going to the background; its page is among the keys for termination |
| `UIApplicationShortcutItems` | [D] | quick actions of the Home Screen |
| `NSSupportsLiveActivities` | B | the app has Live Activities |
| `NSExtension` | D | properties of an app extension |

- Values of `UIBackgroundModes`: `audio`, `bluetooth-central`, `bluetooth-peripheral`, `external-accessory`, `fetch`,
  `location`, `nearby-interaction`, `network-authentication`, `newsstand-content`, `processing`, `push-to-talk`,
  `remote-notification`, `screen-capture`, `voip`.
- In a quick action: `UIApplicationShortcutItemType`, `UIApplicationShortcutItemTitle`,
  `UIApplicationShortcutItemSubtitle`, `UIApplicationShortcutItemIconType`, `UIApplicationShortcutItemIconSymbolName`,
  `UIApplicationShortcutItemIconFile` (S each) and `UIApplicationShortcutItemUserInfo` (D). An icon file takes
  precedence over an icon type
  (https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/iPhoneOSKeys.html).
- In `NSExtension`: `NSExtensionPointIdentifier` (S), `NSExtensionPrincipalClass` (S), `NSExtensionMainStoryboard` (S),
  `NSExtensionAttributes` (D). Extension points of ordinary apps, among those its page lists:
  `com.apple.widgetkit-extension`, `com.apple.share-services`, `com.apple.ui-services`,
  `com.apple.usernotifications.service`, `com.apple.usernotifications.content-extension`,
  `com.apple.intents-service`, `com.apple.intents-ui-service`, `com.apple.keyboard-service`,
  `com.apple.Safari.extension`, `com.apple.Safari.content-blocker`, `com.apple.spotlight.index`,
  `com.apple.authentication-services-credential-provider-ui`.

## Network

`NSAppTransportSecurity` (D) changes what the system demands of connections.

| Key inside it | Type | Meaning |
| --- | --- | --- |
| `NSAllowsArbitraryLoads` | B | no restriction for any connection |
| `NSAllowsArbitraryLoadsForMedia` | B | none for media loaded by AVFoundation |
| `NSAllowsArbitraryLoadsInWebContent` | B | none for requests of web views |
| `NSAllowsLocalNetworking` | B | local resources may load |
| `NSExceptionDomains` | D | settings by domain, next table |
| `NSPinnedDomains` | D | certificates expected, by domain |
| `NSRequiresNIAPTLSPackageVersion` * | S | `none`, `FCP_v2.1` or `recommended` |

| Key of a domain | Type | Meaning |
| --- | --- | --- |
| `NSIncludesSubdomains` * | B | subdomains too |
| `NSExceptionAllowsInsecureHTTPLoads` * | B | plain HTTP is allowed |
| `NSExceptionMinimumTLSVersion` * | S | `TLSv1.0`, `TLSv1.1`, `TLSv1.2` or `TLSv1.3` |
| `NSExceptionRequiresForwardSecrecy` * | B | overrides the demand for forward secrecy |
| `NSRequiresCertificateTransparency` * | B | obsolete |
| `NSPinnedCAIdentities` *, `NSPinnedLeafIdentities` * | [D] | in a pinned domain: authorities or leaf certificates, each by `SPKI-SHA256-BASE64` (S) |

The keys marked * have their page directly below the list of keys.

| Other key | Type | Meaning |
| --- | --- | --- |
| `NSBonjourServices` | [S] | Bonjour types the app browses |
| `UIRequiresPersistentWiFi` | B | the app needs a Wi-Fi connection |

## Reasons for access to protected things

Each is a text (S) shown to the user when the app asks, except where noted.

| Key | What is asked for |
| --- | --- |
| `NSCameraUsageDescription` | camera |
| `NSMicrophoneUsageDescription` | microphone |
| `NSPhotoLibraryUsageDescription` | photo library |
| `NSPhotoLibraryAddUsageDescription` | adding to the photo library only |
| `NSLocationWhenInUseUsageDescription` | location while the app is in use |
| `NSLocationAlwaysAndWhenInUseUsageDescription` | location at all times |
| `NSLocationAlwaysUsageDescription` | the same, iOS 8 to 10 |
| `NSLocationUsageDescription` | location, iOS 6 to 8 |
| `NSLocationTemporaryUsageDescriptionDictionary` | D: reasons for temporary access |
| `NSLocationDefaultAccuracyReduced` | B: reduced accuracy is asked for by default |
| `NSContactsUsageDescription` | contacts |
| `NSCalendarsFullAccessUsageDescription` | reading and writing the calendar |
| `NSCalendarsWriteOnlyAccessUsageDescription` | adding events only |
| `NSCalendarsUsageDescription` | calendar, until iOS 17 |
| `NSRemindersFullAccessUsageDescription` | reminders |
| `NSRemindersUsageDescription` | reminders, until iOS 17 |
| `NSFaceIDUsageDescription` | Face ID |
| `NSUserTrackingUsageDescription` | data that can track a person or device |
| `NSLocalNetworkUsageDescription` | local network |
| `NSBluetoothAlwaysUsageDescription` | Bluetooth |
| `NSBluetoothPeripheralUsageDescription` | Bluetooth peripherals, until iOS 13 |
| `NSMotionUsageDescription` | motion data |
| `NSSpeechRecognitionUsageDescription` | speech recognition |
| `NSSiriUsageDescription` | Siri |
| `NSAppleMusicUsageDescription` | media library |
| `NSHealthShareUsageDescription` | reading health data |
| `NSHealthUpdateUsageDescription` | saving health data |
| `NSHomeKitUsageDescription` | home configuration |
| `NFCReaderUsageDescription` | NFC hardware |
| `NSFocusStatusUsageDescription` | focus status |
| `NSNearbyInteractionUsageDescription` | nearby devices |
| `NSAlarmKitUsageDescription` | scheduling alarms |
| `NSVoIPUsageDescription` | calls over the internet in the background |

## Store and distribution

| Key | Type | Meaning |
| --- | --- | --- |
| `ITSAppUsesNonExemptEncryption` | B | the app uses encryption |
| `SKAdNetworkItems` | [D] | advertising networks, each by `SKAdNetworkIdentifier` |
| `CKSharingSupported` | B | the app supports CloudKit sharing |

## Entitlements

| Entitlement | Type | Meaning and values |
| --- | --- | --- |
| `aps-environment` | S | push notifications: `development` or `production` |
| `com.apple.developer.usernotifications.critical-alerts` | B | critical alerts |
| `com.apple.developer.usernotifications.filtering` | B | notifications may be received without being shown |
| `keychain-access-groups` | [S] | keychain groups whose items the app may share |
| `com.apple.security.application-groups` | [S] | app groups, written `group.<name>`; their apps share a container |
| `com.apple.developer.icloud-services` | [S] | `CloudDocuments`, `CloudKit`, `CloudKit-Anonymous` |
| `com.apple.developer.icloud-container-identifiers` | [S] | iCloud containers |
| `com.apple.developer.icloud-container-environment` | S | `Development` or `Production` |
| `com.apple.developer.ubiquity-kvstore-identifier` | S | container of the iCloud key-value store |
| `com.apple.developer.associated-domains` | [S] | domains for universal links, shared credentials and App Clips |
| `com.apple.developer.applesignin` | [S] | Sign in with Apple: `Default` |
| `com.apple.developer.in-app-payments` | [S] | merchant IDs for Apple Pay |
| `com.apple.developer.pass-type-identifiers` | [S] | pass types the app may reach in Wallet |
| `com.apple.developer.default-data-protection` | S | `NSFileProtectionComplete`, `NSFileProtectionCompleteUnlessOpen`, `NSFileProtectionCompleteUntilFirstUserAuthentication`, `NSFileProtectionNone` |
| `com.apple.developer.devicecheck.appattest-environment` | S | App Attest: `development` or `production` |
| `com.apple.developer.authentication-services.autofill-credential-provider` | B | the app gives user names and passwords to AutoFill |
| `com.apple.developer.siri` | B | Siri requests |
| `com.apple.developer.healthkit` | B | health data |
| `com.apple.developer.homekit` | B | home accessories |
| `com.apple.developer.game-center` | B | Game Center |
| `com.apple.developer.weatherkit` | B | WeatherKit |
| `com.apple.developer.family-controls` | B | parental controls |
| `com.apple.developer.group-session` | B | shared group activities |
| `com.apple.developer.web-browser` | B | the app may be the default browser |
| `com.apple.developer.mail-client` | B | the app may be the default mail app |
| `com.apple.developer.carplay-audio` | B | audio app in CarPlay |
| `com.apple.developer.networking.wifi-info` | B | information on the connected Wi-Fi network |
| `com.apple.developer.networking.multicast` | B | multicast traffic |
| `com.apple.developer.networking.networkextension` | [S] | network extensions, values on its page |
| `com.apple.developer.nfc.readersession.formats` | [S] | NFC formats: `TAG` |
| `com.apple.developer.kernel.increased-memory-limit` | B | a higher memory limit helps the app |

## Without a name here

- In-app purchase: https://developer.apple.com/documentation/storekit/in-app-purchase names no entitlement that an
  app declares, nor does the list of entitlements beside those for external purchases.
- Time-sensitive notifications: the list of entitlements has none, and the page of the interruption level
  (https://developer.apple.com/documentation/usernotifications/unnotificationinterruptionlevel/timesensitive) was
  searched for one without a result.
- What the simulator does with a missing, empty or wrong value is not described on these pages and is for a probe or
  a recording to show.
