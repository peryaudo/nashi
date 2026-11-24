// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_unicode_spaces(_ r: Recorder) {
    r.record("noBreakSpace", "ab\u{A0}cd".capitalized)
    r.record("lineSeparator", "ab\u{2028}cd".capitalized)
    r.record("ideographicSpace", "ab\u{3000}cd".capitalized)
}
