// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_compare_to(_ r: Recorder) {
    let declaration: (NSSortDescriptor, Any, Any) -> ComparisonResult = { $0.compare($1, to: $2) }
    _ = declaration
    r.record("compiled", true)
}
