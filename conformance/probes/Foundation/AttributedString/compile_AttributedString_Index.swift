// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Index.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Index(_ r: Recorder) {
    let type: Any.Type = AttributedString.Index.self
    _ = type
    r.record("compiled", true)
}
