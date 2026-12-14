// SPDX-License-Identifier: Apache-2.0
// Compile probe of Range.init(_:in:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_Range_init_in_attributed_range(_ r: Recorder) {
    let signature: (Range<AttributedString.Index>, String) -> Range<String.Index>? = { Range($0, in: $1) }
    _ = signature
    r.record("compiled", true)
}
