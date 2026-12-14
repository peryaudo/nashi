// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_comparator(_ r: Recorder) {
    let declaration: (NSSortDescriptor) -> Comparator = { $0.comparator }
    _ = declaration
    r.record("compiled", true)
}
