// SPDX-License-Identifier: Apache-2.0
// T11 (main): stackSize of Thread.main.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t11_stacksize_main(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }

    r.record("stackSize", Thread.main.stackSize)
}
