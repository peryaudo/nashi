// SPDX-License-Identifier: Apache-2.0
// store(in:) of AnyCancellable puts the instance itself into the set and does not cancel it.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_store_set(_ r: Recorder) {
    var count = 0
    let cancellable = AnyCancellable { count += 1 }
    var set = Set<AnyCancellable>()
    cancellable.store(in: &set)
    r.record("count", set.count)
    r.record("contains", set.contains(cancellable))
    r.record("cancels", count)
}
