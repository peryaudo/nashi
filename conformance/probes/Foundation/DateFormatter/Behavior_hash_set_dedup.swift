// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Behavior_hash_set_dedup(_ r: Recorder) {
    let values: [DateFormatter.Behavior] = [.default, .behavior10_4, .default, .behavior10_4]
    r.record("count", Set(values).count)
    r.record("hashEqualForSameCase", values[0].hashValue == values[2].hashValue)
}
