// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_allowEvaluation(_ r: Recorder) {
    let declaration: (NSSortDescriptor) -> Void = { $0.allowEvaluation() }
    _ = declaration
    r.record("compiled", true)
}
