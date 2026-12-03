// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_waitUntilFinished_other(_ r: Recorder) {
    let operation = Operation()
    let f: () -> Void = operation.waitUntilFinished
    _ = f
    r.record("compiled", true)
}
