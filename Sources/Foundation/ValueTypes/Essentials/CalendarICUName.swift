// SPDX-License-Identifier: Apache-2.0
// The name ICU gives the calendar of a DateFormatter (docs/spec/Foundation/DateFormatter.md,
// "Ended the process").

internal import _FoundationICU
internal import NashiRuntime

extension Calendar.Identifier {
    /// The name ICU gives the calendar; a calendar ICU has no data for cannot be formatted yet.
    var icuName: String {
        let name = _cfCalendarIdentifier
        if !Calendar.Identifier.knownToICU.contains(name) {
            nashiUnimplemented("DateFormatter.calendar")
        }
        return name
    }

    /// The calendar names ICU has data for.
    private static let knownToICU: Set<String> = {
        var status = U_ZERO_ERROR
        guard let values = swift_ucal_getKeywordValuesForLocale("calendar", "", 0, &status) else {
            preconditionFailure("ICU lists no calendars")
        }
        defer { swift_uenum_close(values) }
        var names: Set<String> = []
        while true {
            var length: Int32 = 0
            guard let name = swift_uenum_next(values, &length, &status) else { break }
            names.insert(String(cString: name))
        }
        return names
    }()
}
