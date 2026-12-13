// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.escapedTemplate(for:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_escapedTemplate(_ r: Recorder) {
    let f: (String) -> String = NSRegularExpression.escapedTemplate(for:)
    _ = f
    r.record("compiled", true)
}
