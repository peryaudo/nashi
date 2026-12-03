// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_isFinished(_ r: Recorder) {
    let path: KeyPath<Operation, Bool> = \Operation.isFinished
    _ = path
    r.record("compiled", true)
}
