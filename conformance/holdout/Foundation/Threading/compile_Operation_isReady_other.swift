// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_isReady_other(_ r: Recorder) {
    let operation = Operation()
    let ready: Bool = operation.isReady
    _ = ready
    r.record("compiled", true)
}
