// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_partial_grapheme(_ r: Recorder) {
    r.record("value", "e\u{301}".caseInsensitiveCompare("E").rawValue)
    r.record("prefixOfDecomposed", "E".caseInsensitiveCompare("e\u{301}").rawValue)
}
