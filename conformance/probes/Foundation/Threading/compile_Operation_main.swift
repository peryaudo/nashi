// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_main(_ r: Recorder) {
    let f: (Operation) -> () -> Void = Operation.main
    _ = f
    r.record("compiled", true)
}
