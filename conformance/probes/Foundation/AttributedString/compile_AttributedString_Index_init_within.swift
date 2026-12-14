// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Index.init(_:within:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Index_init_within(_ r: Recorder) {
    let signature: (String.Index, AttributedString) -> AttributedString.Index? = AttributedString.Index.init(_:within:)
    _ = signature
    r.record("compiled", true)
}
