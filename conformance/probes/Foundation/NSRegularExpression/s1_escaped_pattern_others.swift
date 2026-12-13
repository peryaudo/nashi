// SPDX-License-Identifier: Apache-2.0
// S1: escapedPattern(for:) of characters outside printable ASCII.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_s1_escaped_pattern_others(_ r: Recorder) {
    r.record("escaped", ["\t", "\n", "\r", "\u{E9}", "\u{1F44D}", "\u{2028}"].map { NSRegularExpression.escapedPattern(for: $0) })
}
