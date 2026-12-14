// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.insert(_:at:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_insert_at(_ r: Recorder) {
    let signature: (inout AttributedString, AttributedSubstring, AttributedString.Index) -> Void = {
        $0.insert($1, at: $2)
    }
    _ = signature
    r.record("compiled", true)
}
