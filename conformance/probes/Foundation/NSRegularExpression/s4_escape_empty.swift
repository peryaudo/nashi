// SPDX-License-Identifier: Apache-2.0
// S4: escaping the empty string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_s4_escape_empty(_ r: Recorder) {
    r.record("pattern", NSRegularExpression.escapedPattern(for: ""))
    r.record("template", NSRegularExpression.escapedTemplate(for: ""))
}
