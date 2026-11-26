// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether store(in:) called on an AnyCancellable from generic code over Cancellable appends the instance itself or a wrapper.
// The public set observes the same behavior with other inputs in any_cancellable_store_through_generic.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_store_through_generic_other(_ r: Recorder) {
    func keep<T: Cancellable>(_ value: T, in list: inout [AnyCancellable]) {
        value.store(in: &list)
    }
    var count = 0
    let cancellable = AnyCancellable { count += 1 }
    var list: [AnyCancellable] = []
    for _ in 0..<2 {
        keep(cancellable, in: &list)
    }
    r.record("count", list.count)
    r.record("stores the instance", list.allSatisfy { $0 === cancellable })
    list.removeAll()
    r.record("cancels after removal", count)
}
