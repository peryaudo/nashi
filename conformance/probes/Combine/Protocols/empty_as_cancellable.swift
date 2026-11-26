// SPDX-License-Identifier: Apache-2.0
// The empty subscription used as a Cancellable.
import Combine
import ProbeKit

func probe_Combine_Protocols_empty_as_cancellable(_ r: Recorder) {
    let cancellable: any Cancellable = Subscriptions.empty
    cancellable.cancel()
    let all: [any Cancellable] = [Subscriptions.empty, Subscriptions.empty]
    all.forEach { $0.cancel() }
    r.record("count", all.count)
}
