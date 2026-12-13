// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_AttributedSubstring_other(_ r: Recorder) {
    let type: Any.Type = AttributedSubstring.self
    r.record("isType", type == type)
}
