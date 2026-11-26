// SPDX-License-Identifier: Apache-2.0
// A cancellable that was cancelled can still be stored, and its closure does not run again.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_store_cancelled(_ r: Recorder) {
    var count = 0
    var set = Set<AnyCancellable>()
    func add() {
        let cancellable = AnyCancellable { count += 1 }
        cancellable.cancel()
        cancellable.store(in: &set)
    }
    add()
    r.record("stored", set.count)
    set.removeAll()
    r.record("cancels", count)
}
