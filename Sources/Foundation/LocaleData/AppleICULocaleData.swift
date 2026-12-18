// SPDX-License-Identifier: Apache-2.0

internal import _FoundationICU

@_silgen_name("nashi_apple_icu_resource")
private func appleICUResource(
    _ locale: UnsafePointer<CChar>, _ path: UnsafePointer<CChar>, _ kind: Int32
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
        return resourceString(locale: locale, path: path, kind: .unit)
    }

    static func durationClockPattern(locale: String, key: String) -> String? {
        resourceString(locale: locale, path: "durationUnits/\(key)", kind: .unit)
    }

    package static func localeString(locale: String, path: String) -> String? {
        resourceString(locale: locale, path: path, kind: .locales)
    }

    // Inherited language-level resources can miss regional grouping conventions.
    // Let the toolchain supply the regional pattern or symbol in that case.
    static func regionalNumberString(locale: String, path: String) -> String? {
        guard let resource = appleICUResource(locale, path, ResourceKind.locales.rawValue) else { return nil }
        defer { swift_ures_close(resource) }
        var status = U_ZERO_ERROR
        guard let actual = swift_ures_getLocaleByType(resource, ULOC_ACTUAL_LOCALE, &status),
              status.rawValue <= 0 else { return nil }
        let base = locale.prefix(while: { $0 != "@" })
        let region = base.split(separator: "_").dropFirst().first { $0.count == 2 || $0.count == 3 }
        if let region, !String(cString: actual).split(separator: "_").contains(region) {
            return nil
        }
        var length: Int32 = 0
        let text = swift_ures_getString(resource, &length, &status)
        return decode(text, length, status)
    }

    private enum ResourceKind: Int32 {
        case unit = 0
        case rbnf = 1
        case locales = 2
    }

    private static func resourceString(locale: String, path: String, kind: ResourceKind) -> String? {
        guard let resource = appleICUResource(locale, path, kind.rawValue) else { return nil }
        defer { swift_ures_close(resource) }
        var status = U_ZERO_ERROR
        var length: Int32 = 0
        let text = swift_ures_getString(resource, &length, &status)
        return decode(text, length, status)
    }

    package static func spelloutRules(locale: String) -> String? {
        guard let resource = appleICUResource(locale, "RBNFRules/SpelloutRules", ResourceKind.rbnf.rawValue) else { return nil }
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
