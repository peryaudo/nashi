// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_removeDependency(_ r: Recorder) {
    let f: (Operation) -> (Operation) -> Void = Operation.removeDependency(_:)
    _ = f
    r.record("compiled", true)
}
