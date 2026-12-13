// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nstimezone: the class and
// https://developer.apple.com/documentation/foundation/nstimezone/default, the default time zone
// of the app, which `Date.description(with:)` reads when it is given a locale
// (docs/spec/Foundation/Date.md, A17). swift-foundation keeps that zone for this property; a zone
// set does not change `TimeZone.current` (`nstimezone_default_followed_by_time_zone_current`).

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials

@objc(NSTimeZone)
open class NSTimeZone: NSObject, NSSecureCoding {
    // Keyed fields recorded in docs/spec/Foundation/DateComponents.md, U12.
    open class var supportsSecureCoding: Bool { true }
    internal let value: TimeZone

    internal init(_ value: TimeZone) {
        self.value = value
        super.init()
    }

    internal static func archiveObject(for value: TimeZone) -> NSTimeZone {
        if value == .autoupdatingCurrent { return NSLocalTimeZone() }
        return NSTimeZone(value)
    }

    @objc(initWithName:)
    public convenience init?(name tzName: String) {
        guard let zone = TimeZone(identifier: tzName) else { return nil }
        self.init(zone)
    }

    @objc open var name: String { value.identifier }

    open func secondsFromGMT(for aDate: Date) -> Int {
        value.secondsFromGMT(for: aDate)
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? TimeZone else { return false }
        return value == other
    }

    open override var hash: Int { value.hashValue }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "NS.name"),
              let zone = TimeZone(identifier: name as String),
              coder.decodeObject(of: NSData.self, forKey: "NS.data") != nil
        else { return nil }
        value = zone
        super.init()
    }

    open func encode(with coder: NSCoder) {
        let name = value.identifier
        let data = self.data
        let object = data.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
        coder.encode(name as NSString, forKey: "NS.name")
        coder.encode(object, forKey: "NS.data")
    }

    open class var `default`: TimeZone {
        get {
            TimeZone._default
        }
        set {
            TimeZone._default = newValue
        }
    }
}

// The local-zone archive carries its identity entirely in the class record (U12).
@objc(NSLocalTimeZone)
internal final class NSLocalTimeZone: NSTimeZone {
    internal init() {
        super.init(.autoupdatingCurrent)
    }

    required init?(coder: NSCoder) {
        super.init(.autoupdatingCurrent)
    }

    override func encode(with coder: NSCoder) {
        // The local zone has no keyed fields.
    }
}
