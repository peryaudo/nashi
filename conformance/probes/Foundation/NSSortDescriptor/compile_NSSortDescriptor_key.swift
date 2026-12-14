// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_key(_ r: Recorder) {
    let declaration: (NSSortDescriptor) -> String? = { $0.key }
    _ = declaration
    r.record("compiled", true)
}
