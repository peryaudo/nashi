// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_cancel(_ r: Recorder) {
    let f: (Operation) -> () -> Void = Operation.cancel
    _ = f
    r.record("compiled", true)
}
