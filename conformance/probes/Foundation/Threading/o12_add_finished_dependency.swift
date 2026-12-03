// SPDX-License-Identifier: Apache-2.0
// O12: addDependency(_:) of an operation that has already finished leaves the receiver ready.
import Foundation
import ProbeKit

func probe_Foundation_Threading_o12_add_finished_dependency(_ r: Recorder) {
    let a = Operation()
    a.start()
    let b = Operation()
    b.addDependency(a)
    r.record("dependency_finished", a.isFinished)
    r.record("ready", b.isReady)
    r.record("count", b.dependencies.count)
}
