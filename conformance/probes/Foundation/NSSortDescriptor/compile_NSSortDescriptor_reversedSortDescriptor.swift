// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_reversedSortDescriptor(_ r: Recorder) {
    let declaration: (NSSortDescriptor) -> Any = { $0.reversedSortDescriptor }
    _ = declaration
    r.record("compiled", true)
}
