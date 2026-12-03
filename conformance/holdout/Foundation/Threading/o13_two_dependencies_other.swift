// SPDX-License-Identifier: Apache-2.0
// O13: an operation with 3 dependencies is not ready until all have finished (run in the order [2,
// 0, 1]), and dependencies lists them in the order they were added.
import Foundation
import ProbeKit

func probe_Foundation_Threading_o13_two_dependencies_other(_ r: Recorder) {
    let deps = (0..<3).map { _ in Operation() }
    let b = Operation()
    for d in deps { b.addDependency(d) }
    r.record("order_of_adding", b.dependencies.count == 3 && zip(b.dependencies, deps).allSatisfy { $0 === $1 })
    var ready: [Bool] = [b.isReady]
    for i in [2, 0, 1] {
        deps[i].start()
        ready.append(b.isReady)
    }
    r.record("ready_after_each", ready)
}
