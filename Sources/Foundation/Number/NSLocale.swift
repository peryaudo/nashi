// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nslocale: the class,
// https://developer.apple.com/documentation/foundation/nslocale/init(localeidentifier:), which
// makes an object that `NSNumber.description(withLocale:)` reads as the locale of that
// identifier, and https://developer.apple.com/documentation/foundation/nslocale/init(coder:),
// which `NSCoding` requires in the class itself, with `encode(with:)`,
// `supportsSecureCoding` and `localeIdentifier`. The other members are in
// Sources/Foundation/Locale/NSLocaleMembers.swift (docs/spec/Foundation/Locale.md).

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
        let identifier = name as String
        originalIdentifier = identifier
        locale = Locale(identifier: identifier)
        super.init()
    }

    open func encode(with coder: NSCoder) {
        coder.encode(locale.identifier as NSString, forKey: "NS.identifier")
    }

    internal let locale: Locale
    private let originalIdentifier: String?

    internal var identifierForLanguageComponents: String {
        originalIdentifier ?? locale.identifier
    }

    @objc open var localeIdentifier: String { locale.identifier }

    @objc(initWithLocaleIdentifier:)
    public init(localeIdentifier string: String) {
        originalIdentifier = string
        locale = Locale(identifier: string)
        super.init()
    }

    internal init(locale: Locale) {
        originalIdentifier = nil
        self.locale = locale
        super.init()
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSLocale else { return false }
        return locale == other.locale
    }

    open override var hash: Int { locale.hashValue }
}

// The value's reference keeps the underlying locale, including its updating behavior.
internal final class SwiftLocaleReference: NSLocale {}
