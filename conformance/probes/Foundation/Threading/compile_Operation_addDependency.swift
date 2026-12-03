// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_addDependency(_ r: Recorder) {
    let f: (Operation) -> (Operation) -> Void = Operation.addDependency(_:)
    _ = f
    r.record("compiled", true)
}
