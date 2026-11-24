// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_hashable_set(_ r: Recorder) {
    let set: Set<NumberFormatter.RoundingMode> = [.up, .down, .up, .halfEven]
    r.record("count", set.count)
    r.record("containsFloor", set.contains(.floor))
}
