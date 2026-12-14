// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_custom_string_comparison_variant(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    var comparator = String.Comparator(options: [.numeric, .caseInsensitive], locale: locale)
    let forward = comparator.compare("p4", "P12")
    comparator.order = .reverse
    r.record("results", [forward.rawValue, comparator.compare("p4", "P12").rawValue, comparator.compare("p4", "P4").rawValue])
}
