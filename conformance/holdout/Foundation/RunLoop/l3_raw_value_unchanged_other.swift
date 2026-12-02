// SPDX-License-Identifier: Apache-2.0
// L3 with other strings: rawValue gives back the string a mode was made from, unchanged.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_l3_raw_value_unchanged_other(_ r: Recorder) {
    r.record("tab", RunLoop.Mode("a\tb").rawValue)
    r.record("emoji", RunLoop.Mode(rawValue: "\u{1F600}").rawValue)
    r.record("precomposed", RunLoop.Mode("\u{E9}").rawValue)
    r.record("long", RunLoop.Mode(String(repeating: "m", count: 300)).rawValue.count)
}
