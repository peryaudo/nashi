// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringAttributeMutation.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringAttributeMutation(_ r: Recorder) {
    let type: Any.Type = (any AttributedStringAttributeMutation).self
    _ = type
    r.record("compiled", true)
}
