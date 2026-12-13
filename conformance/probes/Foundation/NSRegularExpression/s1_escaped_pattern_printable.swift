// SPDX-License-Identifier: Apache-2.0
// S1: escapedPattern(for:) of every printable ASCII character.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_s1_escaped_pattern_printable(_ r: Recorder) {
    r.record("escaped", (UInt8(0x20)...UInt8(0x7E)).map { NSRegularExpression.escapedPattern(for: String(Character(UnicodeScalar($0)))) })
}
