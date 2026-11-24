// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_case_order(_ r: Recorder) {
    r.record("lowerVsUpperSame", "a".compare("A").rawValue)
    r.record("upperVsLowerNext", "B".compare("a").rawValue)
    r.record("lowerVsUpperNext", "a".compare("B").rawValue)
    r.record("digitVsLetter", "1".compare("a").rawValue)
    r.record("underscoreVsUpper", "_".compare("A").rawValue)
}
