// SPDX-License-Identifier: Apache-2.0
// Compile probe: every Cancellable has store(in:) for a range-replaceable collection of AnyCancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Cancellable_store_collection(_ r: Recorder) {
    func keep<T: Cancellable, C: RangeReplaceableCollection>(_ value: T, in collection: inout C) where C.Element == AnyCancellable {
        value.store(in: &collection)
    }
    let existential: (any Cancellable, inout [AnyCancellable]) -> Void = { $0.store(in: &$1) }
    _ = existential
    r.record("compiles", true)
}
