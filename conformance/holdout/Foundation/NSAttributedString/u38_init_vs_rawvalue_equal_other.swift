// SPDX-License-Identifier: Apache-2.0
// U38: the behavior of the public probe u38_init_vs_rawvalue_equal, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u38_init_vs_rawvalue_equal_other(_ r: Recorder) {
    r.record("equal", NSAttributedString.Key("x.y") == NSAttributedString.Key(rawValue: "x.y"))
}
