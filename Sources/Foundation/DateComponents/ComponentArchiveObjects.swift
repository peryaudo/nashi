// SPDX-License-Identifier: Apache-2.0
import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials

// Keyed representations from docs/spec/Foundation/DateComponents.md, U12.
internal enum ComponentArchiveObjects {
    private static let classes: [(object: NSObject.Type, coding: NSObject.Type)] = [
        (NSCalendar.self, ComponentArchiveCalendar.self),
        (NSLocale.self, ComponentArchiveLocale.self),
        (NSTimeZone.self, ComponentArchiveTimeZone.self),
    ]

    static func archiveClass(for type: AnyClass) -> AnyClass? {
        classes.first { $0.coding == type }?.object
    }

    static func codingClass(for type: AnyClass) -> AnyClass? {
        classes.first { $0.object == type }?.coding
    }
}

@objc(_NashiComponentArchiveCalendar)
internal final class ComponentArchiveCalendar: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let value: Calendar

    init(_ value: Calendar) {
        self.value = value
        super.init()
    }

    @objc(initWithCoder:)
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "NS.identifier"),
              let identifier = Calendar.Identifier(identifierString: name as String),
              let zone = coder.decodeObject(of: ComponentArchiveTimeZone.self, forKey: "NS.timezone")
        else { return nil }

        var calendar = Calendar(identifier: identifier)
        if coder.containsValue(forKey: "NS.locale") {
            guard let locale = coder.decodeObject(of: ComponentArchiveLocale.self, forKey: "NS.locale")
            else { return nil }
            calendar.locale = locale.value
        }
        calendar.timeZone = zone.value
        if coder.containsValue(forKey: "NS.firstwkdy") {
            calendar.firstWeekday = coder.decodeInteger(forKey: "NS.firstwkdy")
        }
        if coder.containsValue(forKey: "NS.mindays") {
            calendar.minimumDaysInFirstWeek = coder.decodeInteger(forKey: "NS.mindays")
        }
        value = calendar
        super.init()
    }

    func encode(with coder: NSCoder) {
        coder.encode(value.identifier._cfCalendarIdentifier as NSString, forKey: "NS.identifier")
        if let locale = value.locale {
            coder.encode(ComponentArchiveLocale(locale), forKey: "NS.locale")
        }
        coder.encode(ComponentArchiveTimeZone(value.timeZone), forKey: "NS.timezone")
        coder.encode(value.firstWeekday, forKey: "NS.firstwkdy")
        coder.encode(value.minimumDaysInFirstWeek, forKey: "NS.mindays")
    }
}

@objc(_NashiComponentArchiveLocale)
internal final class ComponentArchiveLocale: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let value: Locale

    init(_ value: Locale) {
        self.value = value
        super.init()
    }

    @objc(initWithCoder:)
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "NS.identifier")
        else { return nil }
        value = Locale(identifier: name as String)
        super.init()
    }

    func encode(with coder: NSCoder) {
        coder.encode(value.identifier as NSString, forKey: "NS.identifier")
    }
}

@objc(_NashiComponentArchiveTimeZone)
internal final class ComponentArchiveTimeZone: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let value: TimeZone

    init(_ value: TimeZone) {
        self.value = value
        super.init()
    }

    @objc(initWithCoder:)
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "NS.name"),
              let zone = TimeZone(identifier: name as String),
              coder.decodeObject(of: NSData.self, forKey: "NS.data") != nil
        else { return nil }
        value = zone
        super.init()
    }

    func encode(with coder: NSCoder) {
        let name = value.identifier
        let data = TimeZone._dataFromTZFile(name)
        let object = data.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
        coder.encode(name as NSString, forKey: "NS.name")
        coder.encode(object, forKey: "NS.data")
    }
}
