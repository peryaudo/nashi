// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_custom_string_comparison(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    var comparator = String.Comparator(options: [.numeric, .caseInsensitive], locale: locale)
    let forward = comparator.compare("a2", "A10")
    comparator.order = .reverse
    r.record("results", [forward.rawValue, comparator.compare("a2", "A10").rawValue, comparator.compare("a2", "A2").rawValue])
}
