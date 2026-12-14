// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_explicit_posix_string_standard_width_ordering_other(_ r: Recorder) {
    let comparator = String.Comparator(
        options: [.numeric, .caseInsensitive, .widthInsensitive, .forcedOrdering],
        locale: Locale(identifier: "en_US_POSIX")
    )
    r.record("fullwidth_vs_ascii", comparator.compare("Ｂ3", "B3").rawValue)
}
