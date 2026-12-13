// SPDX-License-Identifier: Apache-2.0
// Compile probe of Subprogress: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Subprogress(_ r: Recorder) {
    let type: Any.Type = Subprogress.self
    _ = type
    r.record("compiled", true)
}
