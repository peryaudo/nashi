// SPDX-License-Identifier: Apache-2.0
// Compile probe of StreamDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_StreamDelegate(_ r: Recorder) {
    let type: Any.Type = (any StreamDelegate).self
    _ = type
    r.record("compiled", true)
}
