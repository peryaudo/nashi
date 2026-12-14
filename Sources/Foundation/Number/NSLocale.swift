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
    internal let locale: Locale

    @objc open var localeIdentifier: String { locale.identifier }

    @objc(initWithLocaleIdentifier:)
    public init(localeIdentifier string: String) {
        locale = Locale(identifier: string)
        super.init()
    }

    // docs/spec/Foundation/NSCoding.md K5 records support for secure coding.
    open class var supportsSecureCoding: Bool { true }

    @objc(initWithCoder:)
    public required convenience init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              let identifier = coder.decodeObject(of: NSString.self, forKey: "NS.identifier"),
              coder.error == nil else {
            if coder.error == nil { coder.failWithError(codingError()) }
            return nil
        }
        self.init(localeIdentifier: identifier as String)
    }

    open func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else { return coder.failWithError(codingError()) }
        coder.encode(localeIdentifier, forKey: "NS.identifier")
    }

    internal init(locale: Locale) {
        self.locale = locale
        super.init()
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSLocale else { return false }
        return locale.identifier == other.locale.identifier
    }

    open override var hash: Int { locale.identifier.hashValue }
}

// The value's reference keeps the underlying locale, including its updating behavior.
internal final class SwiftLocaleReference: NSLocale {
    // The coding classes selected by swift-foundation's Locale_ObjC.swift.
    override var classForKeyedArchiver: AnyClass? {
        if locale == .autoupdatingCurrent {
            return AutoLocaleArchive.self
        }
        return NSLocale.self
    }
}

@objc(NSAutoLocale)
internal final class AutoLocaleArchive: NSLocale {
    // Locale.md U26 records that this archive class restores autoupdating behavior.
    @objc(initWithCoder:)
    required init?(coder: NSCoder) {
        super.init(locale: .autoupdatingCurrent)
    }
}
