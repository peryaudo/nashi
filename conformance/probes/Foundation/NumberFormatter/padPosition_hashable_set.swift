// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_padPosition_hashable_set(_ r: Recorder) {
    let set: Set<NumberFormatter.PadPosition> = [.afterPrefix, .afterPrefix, .beforeSuffix]
    r.record("count", set.count)
    r.record("containsAfterSuffix", set.contains(.afterSuffix))
}
