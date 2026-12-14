// SPDX-License-Identifier: Apache-2.0
// Compile probe of String.Index.init(_:within:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_String_Index_init_within(_ r: Recorder) {
    let signature: (AttributedString.Index, String) -> String.Index? = String.Index.init(_:within:)
    _ = signature
    r.record("compiled", true)
}
