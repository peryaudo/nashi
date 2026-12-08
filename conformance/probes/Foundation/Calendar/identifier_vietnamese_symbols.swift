// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_vietnamese_symbols(_ r: Recorder) {
    for loc in ["en_US", "vi_VN"] {
        for (k, id) in [("vietnamese", Calendar.Identifier.vietnamese), ("chinese", .chinese)] {
            var cal = Calendar(identifier: id)
            cal.timeZone = TimeZone(identifier: "UTC")!
            cal.locale = Locale(identifier: loc)
            r.record("\(loc)_\(k)_months", cal.monthSymbols)
            r.record("\(loc)_\(k)_eras", cal.eraSymbols)
        }
    }
}
