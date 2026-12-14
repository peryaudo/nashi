// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.init(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_NSAttributedString_init(_ r: Recorder) {
    let signature: (AttributedString) -> NSAttributedString = NSAttributedString.init(_:)
    _ = signature
    r.record("compiled", true)
}
