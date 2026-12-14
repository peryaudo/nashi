// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_copy_with(_ r: Recorder) {
    let declaration: (NSSortDescriptor, NSZone?) -> Any = { $0.copy(with: $1) }
    _ = declaration
    r.record("compiled", true)
}
