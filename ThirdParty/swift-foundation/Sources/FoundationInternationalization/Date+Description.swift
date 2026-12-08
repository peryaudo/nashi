// SPDX-License-Identifier: Apache-2.0
// Added by Nashi (ThirdParty/swift-foundation/README.md, "What was changed", item 4): the text of
// `Date.description` and `Date.description(with:)` as the framework makes it with its date
// formatter (docs/spec/Foundation/Date.md, A10 to A17). `description` is the constant pattern the
// comment of FoundationEssentials/Date.swift names, in GMT; `description(with:)` is the full date
// and time styles of the locale in the default time zone. The formatter is not lenient, as a
// date formatter is not by default, so a date ICU's calendar cannot hold, NaN among them, gives
// the empty string. The instant is rounded to the nearest millisecond before ICU, which floors
// it, formats it (A23).

#if canImport(FoundationEssentials)
import FoundationEssentials
#endif

internal import _FoundationICU

#if !FOUNDATION_FRAMEWORK
@_dynamicReplacement(for: _dateDescription(_:locale:))
private func _dateDescription_localized(_ date: Date, locale: Locale?) -> String {
    let formatted: String?
    if let locale {
        formatted = _formatDate(date, localeIdentifier: locale.identifier, timeZoneIdentifier: TimeZone.default.identifier,
                                style: UDAT_FULL, pattern: nil)
    } else {
        formatted = _formatDate(date, localeIdentifier: "en_US_POSIX", timeZoneIdentifier: "GMT",
                                style: UDAT_PATTERN, pattern: "uuuu-MM-dd HH:mm:ss '+0000'")
    }
    return formatted ?? ""
}

/// The text of `date` in the given styles or pattern, or nil where ICU writes none.
private func _formatDate(_ date: Date, localeIdentifier: String, timeZoneIdentifier: String, style: UDateFormatStyle, pattern: String?) -> String? {
    let zone = Array(timeZoneIdentifier.utf16)
    let patternUnits = pattern.map { Array($0.utf16) } ?? []
    var status = U_ZERO_ERROR
    let format = zone.withUnsafeBufferPointer { zoneBuffer in
        patternUnits.withUnsafeBufferPointer { patternBuffer in
            udat_open(style, style, localeIdentifier, zoneBuffer.baseAddress, Int32(zoneBuffer.count),
                      pattern == nil ? nil : patternBuffer.baseAddress, pattern == nil ? 0 : Int32(patternBuffer.count), &status)
        }
    }
    guard let format else { return nil }
    defer { udat_close(format) }
    guard status.isSuccess else { return nil }
    udat_setLenient(format, UBool.false)
    return _withResizingUCharBuffer { buffer, size, status in
        udat_format(format, date.udate.rounded(), buffer, size, nil, &status)
    }
}
#endif // !FOUNDATION_FRAMEWORK
