// SPDX-License-Identifier: Apache-2.0

internal import _FoundationICU

@_silgen_name("nashi_apple_icu_resource")
private func appleICUResource(
    _ locale: UnsafePointer<CChar>, _ path: UnsafePointer<CChar>, _ spellout: Int32
) -> OpaquePointer?

package enum AppleICULocaleData {
    package enum Width: String {
        case short = "unitsShort"
        case narrow = "unitsNarrow"
        case long = "units"
    }

    package static func unitPattern(
        locale: String, width: Width, category: String, unit: String, plural: String
    ) -> String? {
        let path = [width.rawValue, category, unit, plural].joined(separator: "/")
        return unitString(locale: locale, path: path)
    }

    static func durationClockPattern(locale: String, key: String) -> String? {
        unitString(locale: locale, path: "durationUnits/\(key)")
    }

    private static func unitString(locale: String, path: String) -> String? {
        guard let resource = appleICUResource(locale, path, 0) else { return nil }
        defer { swift_ures_close(resource) }
        var status = U_ZERO_ERROR
        var length: Int32 = 0
        let text = swift_ures_getString(resource, &length, &status)
        return decode(text, length, status)
    }

    package static func spelloutRules(locale: String) -> String? {
        guard let resource = appleICUResource(locale, "RBNFRules/SpelloutRules", 1) else { return nil }
        defer { swift_ures_close(resource) }
        var localeStatus = U_ZERO_ERROR
        if let resolved = swift_ures_getLocaleByType(resource, ULOC_ACTUAL_LOCALE, &localeStatus),
           localeStatus.rawValue <= 0, String(cString: resolved) == "root" {
            // The root rules format digits and supply no locale's number words.
            return nil
        }
        var rules = ""
        for index in 0..<swift_ures_getSize(resource) {
            var status = U_ZERO_ERROR
            var length: Int32 = 0
            let text = swift_ures_getStringByIndex(resource, index, &length, &status)
            guard let rule = decode(text, length, status) else { return nil }
            rules += rule
        }
        return rules
    }

    private static func decode(
        _ text: UnsafePointer<UInt16>?, _ length: Int32, _ status: UErrorCode
    ) -> String? {
        guard status.rawValue <= U_ZERO_ERROR.rawValue, let text else { return nil }
        return String(decoding: UnsafeBufferPointer(start: text, count: Int(length)), as: UTF16.self)
    }
}
