// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether store(in:) called on an AnyCancellable through the Cancellable protocol stores the instance itself or a wrapper.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_store_through_existential(_ r: Recorder) {
    var count = 0
    let cancellable = AnyCancellable { count += 1 }
    let existential: any Cancellable = cancellable
    var set = Set<AnyCancellable>()
    existential.store(in: &set)
    r.record("count", set.count)
    r.record("stores the instance", set.first === cancellable)
    set.removeAll()
    r.record("cancels after removal", count)
}
