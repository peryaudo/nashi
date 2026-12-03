// SPDX-License-Identifier: Apache-2.0
// M3 (main): OperationQueue.current in the probe's body: nil or the main queue.
import Foundation
import ProbeKit

func probe_Foundation_Threading_m3_current_in_body(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }

    let current = OperationQueue.current
    r.record("nil_is_main", [current == nil, current === OperationQueue.main])
}
