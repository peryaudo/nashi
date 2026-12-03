// SPDX-License-Identifier: Apache-2.0
// O15: a dependency that was cancelled and not started: whether the dependent operation is ready;
// after the dependency was started, it is.
import Foundation
import ProbeKit

func probe_Foundation_Threading_o15_cancelled_dependency(_ r: Recorder) {
    let a = Operation()
    let b = Operation()
    b.addDependency(a)
    a.cancel()
    let afterCancel = b.isReady
    a.start()
    r.record("ready_after_cancel", afterCancel)
    r.record("ready_after_start", b.isReady)
}
