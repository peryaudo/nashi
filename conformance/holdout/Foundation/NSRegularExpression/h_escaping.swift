// SPDX-License-Identifier: Apache-2.0
// Escaping a mixed string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_escaping(_ r: Recorder) {
    let s = "1+1=2? {yes} [no] $5 a-b #c \\d e/f"
    r.record("pattern", NSRegularExpression.escapedPattern(for: s))
    r.record("template", NSRegularExpression.escapedTemplate(for: s))
}
