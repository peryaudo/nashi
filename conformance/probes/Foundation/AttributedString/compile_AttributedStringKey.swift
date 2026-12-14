// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringKey.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringKey(_ r: Recorder) {
    let type: Any.Type = (any AttributedStringKey).self
    _ = type
    r.record("compiled", true)
}
