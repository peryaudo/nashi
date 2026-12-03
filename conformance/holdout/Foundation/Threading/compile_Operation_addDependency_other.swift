// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_addDependency_other(_ r: Recorder) {
    let operation = Operation()
    let f: (Operation) -> Void = operation.addDependency(_:)
    _ = f
    r.record("compiled", true)
}
