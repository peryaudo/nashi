// SPDX-License-Identifier: Apache-2.0
// Compile probe of Range.init(_:in:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_Range_init_in_string_range(_ r: Recorder) {
    let signature: (Range<String.Index>, AttributedString) -> Range<AttributedString.Index>? = {
        Range($0, in: $1)
    }
    _ = signature
    r.record("compiled", true)
}
