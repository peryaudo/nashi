// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeDynamicLookup.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeDynamicLookup(_ r: Recorder) {
    let type: Any.Type = AttributeDynamicLookup.self
    _ = type
    r.record("compiled", true)
}
