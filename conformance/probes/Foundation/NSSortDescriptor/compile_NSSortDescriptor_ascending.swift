// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_ascending(_ r: Recorder) {
    let declaration: (NSSortDescriptor) -> Bool = { $0.ascending }
    _ = declaration
    r.record("compiled", true)
}
