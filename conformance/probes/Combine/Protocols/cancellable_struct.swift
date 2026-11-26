// SPDX-License-Identifier: Apache-2.0
// A structure that conforms to Cancellable.
import Combine
import ProbeKit

func probe_Combine_Protocols_cancellable_struct(_ r: Recorder) {
    final class Flag {
        var raised = false
    }
    struct Stopper: Cancellable {
        let flag: Flag
        func cancel() { flag.raised = true }
    }
    let flag = Flag()
    let cancellable: any Cancellable = Stopper(flag: flag)
    r.record("before", flag.raised)
    cancellable.cancel()
    r.record("after", flag.raised)
}
