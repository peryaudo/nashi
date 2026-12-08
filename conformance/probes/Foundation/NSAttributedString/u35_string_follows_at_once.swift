// SPDX-License-Identifier: Apache-2.0
// U35: string of the attributed string right after mutableString.append("Z") on "abc".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u35_string_follows_at_once(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abc")
    let ms = m.mutableString
    ms.append("Z")
    r.record("string", m.string)
}
