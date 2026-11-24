// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_hashable_set(_ r: Recorder) {
    let set: Set<NumberFormatter.Style> = [.decimal, .percent, .decimal, .currency]
    r.record("count", set.count)
    r.record("containsPercent", set.contains(.percent))
    r.record("containsNone", set.contains(.none))
}
