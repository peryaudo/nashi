// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nslocale: the class and
// https://developer.apple.com/documentation/foundation/nslocale/init(localeidentifier:), which
// make an object that `NSNumber.description(withLocale:)` reads as the locale of that
// identifier.

import ObjectiveC
import FoundationEssentials

@objc(NSLocale)
open class NSLocale: NSObject, NSSecureCoding {
    // Keyed fields recorded in docs/spec/Foundation/DateComponents.md, U12.
    open class var supportsSecureCoding: Bool { true }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "NS.identifier")
        else { return nil }
        locale = Locale(identifier: name as String)
        super.init()
    }

    open func encode(with coder: NSCoder) {
        coder.encode(locale.identifier as NSString, forKey: "NS.identifier")
    }

    internal let locale: Locale

    @objc open var localeIdentifier: String { locale.identifier }

    @objc(initWithLocaleIdentifier:)
    public init(localeIdentifier string: String) {
        locale = Locale(identifier: string)
        super.init()
    }
}
