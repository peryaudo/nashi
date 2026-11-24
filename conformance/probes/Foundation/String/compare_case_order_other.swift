// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_case_order_other(_ r: Recorder) {
    r.record("lowerVsUpperSame", "z".compare("Z").rawValue)
    r.record("upperVsLowerEarlier", "Z".compare("a").rawValue)
    r.record("spaceVsLetter", " ".compare("a").rawValue)
}
