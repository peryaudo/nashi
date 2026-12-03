// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_class_BlockOperation(_ r: Recorder) {
    let type: Operation.Type = BlockOperation.self
    _ = type
    r.record("compiled", true)
}
