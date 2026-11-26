// SPDX-License-Identifier: Apache-2.0
// A set keeps one entry per cancellable instance.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_hash_set(_ r: Recorder) {
    let items = (0..<2).map { _ in AnyCancellable {} }
    var set = Set<AnyCancellable>()
    for item in items + items {
        set.insert(item)
    }
    r.record("count", set.count)
    r.record("contains all", items.allSatisfy { set.contains($0) })
}
