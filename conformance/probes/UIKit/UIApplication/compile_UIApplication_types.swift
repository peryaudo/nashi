// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_UIApplication_types(_ r: Recorder) {
    // Never called: the references are type-checked and no value without a golden is evaluated.
    let _: @MainActor () -> Void = {
        func requireValue<T: Equatable & Hashable & Sendable & SendableMetatype>(_ type: T.Type) {}
        func requireRaw<T: RawRepresentable>(_ type: T.Type) {}
        func requireBitwise<T: BitwiseCopyable>(_ type: T.Type) {}
        if #available(iOS 18.2, *) {
            requireValue(UIApplication.Category.self)
            requireRaw(UIApplication.Category.self)
            requireBitwise(UIApplication.Category.self)
            let _: UIApplication.Category = .webBrowser
            let _: UIApplication.Category? = UIApplication.Category(rawValue: 1)
            let _: (UIApplication.Category) -> Int = { $0.rawValue }
            requireValue(UIApplication.CategoryDefaultError.self)
            let _: any CustomNSError.Type = UIApplication.CategoryDefaultError.self
            let _: any Error.Type = UIApplication.CategoryDefaultError.self
            requireValue(UIApplication.CategoryDefaultError.Code.self)
            requireRaw(UIApplication.CategoryDefaultError.Code.self)
            requireBitwise(UIApplication.CategoryDefaultError.Code.self)
            let _: UIApplication.CategoryDefaultError.Code = .rateLimited
            let _: UIApplication.CategoryDefaultError.Code? = UIApplication.CategoryDefaultError.Code(rawValue: 1)
            let _: (UIApplication.CategoryDefaultError.Code) -> Int = { $0.rawValue }
            let _: String = UIApplication.CategoryDefaultError.retryAvailableDateErrorKey
            let _: String = UIApplication.CategoryDefaultError.statusLastProvidedDateErrorKey
            let _: String = UIApplication.CategoryDefaultError.errorDomain
            let _: UIApplication.CategoryDefaultError.Code = UIApplication.CategoryDefaultError.rateLimited
        }
        let _: UIApplication.LaunchOptionsKey = .bluetoothCentrals
        let _: UIApplication.LaunchOptionsKey = .bluetoothPeripherals
        let _: UIApplication.LaunchOptionsKey = .cloudKitShareMetadata
        let _: UIApplication.LaunchOptionsKey = .eventAttribution
        let _: UIApplication.LaunchOptionsKey = .location
        let _: UIApplication.LaunchOptionsKey = .newsstandDownloads
        let _: UIApplication.LaunchOptionsKey = .remoteNotification
        let _: UIApplication.LaunchOptionsKey = .shortcutItem
        let _: UIApplication.LaunchOptionsKey = .sourceApplication
        let _: UIApplication.LaunchOptionsKey = .url
        let _: UIApplication.LaunchOptionsKey = .userActivityDictionary
        let _: UIApplication.LaunchOptionsKey = .userActivityType
        let _: UIApplication.LaunchOptionsKey = .annotation
        let _: UIApplication.LaunchOptionsKey = .localNotification
        requireValue(UIApplication.ExtensionPointIdentifier.self)
        requireRaw(UIApplication.ExtensionPointIdentifier.self)
        let _: UIApplication.ExtensionPointIdentifier = .keyboard
        let _: (String) -> UIApplication.ExtensionPointIdentifier = { UIApplication.ExtensionPointIdentifier(rawValue: $0) }
        let _: (UIApplication.ExtensionPointIdentifier) -> String = { $0.rawValue }
        requireValue(UIApplication.OpenURLOptionsKey.self)
        requireRaw(UIApplication.OpenURLOptionsKey.self)
        let _: [UIApplication.OpenURLOptionsKey] = [.sourceApplication, .annotation, .openInPlace, .eventAttribution]
        let _: (String) -> UIApplication.OpenURLOptionsKey = { UIApplication.OpenURLOptionsKey(rawValue: $0) }
        let _: (UIApplication.OpenURLOptionsKey) -> String = { $0.rawValue }
    }
    r.record("compiled", true)
}
