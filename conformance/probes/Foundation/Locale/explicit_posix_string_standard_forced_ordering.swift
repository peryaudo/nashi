// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_explicit_posix_string_standard_forced_ordering(_ r: Recorder) {
    let comparator = String.Comparator(
        options: [.numeric, .caseInsensitive, .widthInsensitive, .forcedOrdering],
        locale: Locale(identifier: "en_US_POSIX")
    )
    r.record("case", comparator.compare("A2", "a2").rawValue)
    r.record("leading_zero", comparator.compare("a02", "a2").rawValue)
}
