// SPDX-License-Identifier: Apache-2.0
// Q18: name of a queue set to probe.Threading.q18.other reads back; set to nil, whether it reads
// nil or a default with an address.
import Foundation
import ProbeKit

func probe_Foundation_Threading_q18_name_roundtrip_other(_ r: Recorder) {
    let queue = OperationQueue()
    queue.name = "probe.Threading.q18.other"
    r.record("name", queue.name)
    queue.name = nil
    r.record("after_nil_is_nil_contains_0x", [queue.name == nil, queue.name?.contains("0x") ?? false])
}
