// SPDX-License-Identifier: Apache-2.0
// L3: whether rawValue gives back the string a mode was made from, unchanged.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_l3_raw_value_unchanged(_ r: Recorder) {
    r.record("empty", RunLoop.Mode("").rawValue)
    r.record("space", RunLoop.Mode("a b").rawValue)
    r.record("non_ascii", RunLoop.Mode(rawValue: "\u{30E2}\u{30FC}\u{30C9}").rawValue)
    r.record("combining", RunLoop.Mode("e\u{301}").rawValue)
}
