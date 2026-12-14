// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_selector(_ r: Recorder) {
    let declaration: (NSSortDescriptor) -> Selector? = { $0.selector }
    _ = declaration
    r.record("compiled", true)
}
