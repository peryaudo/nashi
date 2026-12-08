// SPDX-License-Identifier: Apache-2.0
// U38: == of Key("abc") and Key(rawValue: "abc").
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u38_init_vs_rawvalue_equal(_ r: Recorder) {
    r.record("equal", NSAttributedString.Key("abc") == NSAttributedString.Key(rawValue: "abc"))
}
