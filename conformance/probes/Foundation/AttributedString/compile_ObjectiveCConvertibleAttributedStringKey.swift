// SPDX-License-Identifier: Apache-2.0
// Compile probe of ObjectiveCConvertibleAttributedStringKey.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_ObjectiveCConvertibleAttributedStringKey(_ r: Recorder) {
    let type: Any.Type = (any ObjectiveCConvertibleAttributedStringKey).self
    _ = type
    r.record("compiled", true)
}
