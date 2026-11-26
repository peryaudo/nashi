// SPDX-License-Identifier: Apache-2.0
// store(in:) of AnyCancellable appends the instance itself to a collection.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_store_array(_ r: Recorder) {
    let existing = AnyCancellable {}
    let cancellable = AnyCancellable {}
    var list: [AnyCancellable] = [existing]
    cancellable.store(in: &list)
    r.record("count", list.count)
    r.record("first is existing", list.first === existing)
    r.record("last is stored", list.last === cancellable)
}
