// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_ns_attributed_string(_ r: Recorder) {
    let signature: (NSAttributedString) -> AttributedString = AttributedString.init(_:)
    _ = signature
    r.record("compiled", true)
}
