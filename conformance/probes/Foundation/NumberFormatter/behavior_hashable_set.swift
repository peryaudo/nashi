// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_behavior_hashable_set(_ r: Recorder) {
    let set: Set<NumberFormatter.Behavior> = [.default, .behavior10_4, .default]
    r.record("count", set.count)
}
