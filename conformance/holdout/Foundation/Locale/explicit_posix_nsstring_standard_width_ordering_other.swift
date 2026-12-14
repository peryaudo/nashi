// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_explicit_posix_nsstring_standard_width_ordering_other(_ r: Recorder) {
    let fullwidth = "Ｂ3" as NSString
    let result = fullwidth.compare(
        "B3",
        options: [.numeric, .caseInsensitive, .widthInsensitive, .forcedOrdering],
        range: NSRange(location: 0, length: fullwidth.length),
        locale: Locale(identifier: "en_US_POSIX")
    )
    r.record("fullwidth_vs_ascii", result.rawValue)
}
