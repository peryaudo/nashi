// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init().
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_empty(_ r: Recorder) {
    let signature: () -> AttributedString = { AttributedString.init() }
    _ = signature
    r.record("compiled", true)
}
