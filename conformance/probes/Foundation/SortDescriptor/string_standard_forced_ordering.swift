// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_string_standard_forced_ordering(_ r: Recorder) {
    let comparator = String.StandardComparator.localizedStandard
    r.record("case", comparator.compare("A2", "a2").rawValue)
    r.record("leading_zero", comparator.compare("a02", "a2").rawValue)
}
