// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_string_standard_width_ordering(_ r: Recorder) {
    let comparator = String.StandardComparator.localizedStandard
    r.record("fullwidth_vs_ascii", comparator.compare("Ａ2", "A2").rawValue)
}
