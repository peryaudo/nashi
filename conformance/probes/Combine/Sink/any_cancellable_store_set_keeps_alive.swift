// SPDX-License-Identifier: Apache-2.0
// A set that holds an AnyCancellable keeps it from cancelling until the set lets it go.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_store_set_keeps_alive(_ r: Recorder) {
    var count = 0
    var set = Set<AnyCancellable>()
    func add() {
        let cancellable = AnyCancellable { count += 1 }
        cancellable.store(in: &set)
    }
    for _ in 0..<1 {
        add()
    }
    r.record("stored", set.count)
    r.record("while stored", count)
    set.removeAll()
    r.record("after removal", count)
}
