// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_localized_string_for_calendar(_ r: Recorder) {
    let receivers: [String] = ["en_US", "fr_FR", "ja_JP", "en_US_POSIX", ""]
    let ids: [Calendar.Identifier] = [.gregorian, .buddhist, .japanese, .islamic, .iso8601, .chinese, .hebrew, .persian]
    for rc in receivers {
        let l = Locale(identifier: rc)
        for c in ids {
            r.record("r:" + rc + "|c:\(c)", l.localizedString(for: c))
        }
    }
}
