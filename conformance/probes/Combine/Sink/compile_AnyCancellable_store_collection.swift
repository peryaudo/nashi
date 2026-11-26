// SPDX-License-Identifier: Apache-2.0
// Compile probe: store(in:) takes a range-replaceable collection of AnyCancellable by reference.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_AnyCancellable_store_collection(_ r: Recorder) {
    func keep<C: RangeReplaceableCollection>(_ cancellable: AnyCancellable, in collection: inout C) where C.Element == AnyCancellable {
        cancellable.store(in: &collection)
    }
    let array: (AnyCancellable, inout [AnyCancellable]) -> Void = { keep($0, in: &$1) }
    _ = array
    r.record("compiles", true)
}
