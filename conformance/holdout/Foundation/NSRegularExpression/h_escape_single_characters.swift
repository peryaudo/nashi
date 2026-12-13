// SPDX-License-Identifier: Apache-2.0
// Escaping single characters.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_escape_single_characters(_ r: Recorder) {
    let c = ["*", "?", "+", "[", "]", "(", ")", "{", "}", "^", "$", "|", "\\", ".", "/", "-", "#"]
    r.record("pattern", c.map { NSRegularExpression.escapedPattern(for: $0) })
    r.record("template", c.map { NSRegularExpression.escapedTemplate(for: $0) })
}
