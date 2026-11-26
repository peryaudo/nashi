// SPDX-License-Identifier: Apache-2.0
// An array that holds an AnyCancellable keeps it from cancelling until the array lets it go.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_store_array_keeps_alive(_ r: Recorder) {
    var count = 0
    var list: [AnyCancellable] = []
    func add() {
        let cancellable = AnyCancellable { count += 1 }
        cancellable.store(in: &list)
    }
    add()
    add()
    r.record("while stored", count)
    list.removeLast()
    r.record("after one removal", count)
    list.removeAll()
    r.record("after removal", count)
}
