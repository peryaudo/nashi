// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.AttributeMergePolicy.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_AttributeMergePolicy(_ r: Recorder) {
    let type: Any.Type = AttributedString.AttributeMergePolicy.self
    _ = type
    r.record("compiled", true)
}
