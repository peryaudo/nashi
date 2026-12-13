// SPDX-License-Identifier: Apache-2.0
// S2: escapedTemplate(for:) of every printable ASCII character.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_s2_escaped_template_printable(_ r: Recorder) {
    r.record("escaped", (UInt8(0x20)...UInt8(0x7E)).map { NSRegularExpression.escapedTemplate(for: String(Character(UnicodeScalar($0)))) })
}
