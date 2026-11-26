// SPDX-License-Identifier: Apache-2.0
// The entry store(in:) makes keeps the Cancellable alive until the set lets it go.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_retains(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    weak var weakCounter: Counter?
    var set = Set<AnyCancellable>()
    func add() {
        let counter = Counter()
        weakCounter = counter
        counter.store(in: &set)
    }
    add()
    r.record("alive while stored", weakCounter != nil)
    set.removeAll()
    r.record("alive after removal", weakCounter != nil)
}
