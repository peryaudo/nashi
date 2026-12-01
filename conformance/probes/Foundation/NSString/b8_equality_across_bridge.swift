// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b8_equality_across_bridge(_ r: Recorder) {
    let pairs: [(String, String)] = [("abc", "abc"), ("\u{E9}", "e\u{301}")]
    r.record("nsstring_equal_op", pairs.map { ($0.0 as NSString) == ($0.1 as NSString) })
    r.record("isEqual_any", pairs.map { ($0.0 as NSString).isEqual($0.1 as Any?) })
    r.record("string_equal_op", pairs.map { $0.0 == $0.1 })
}
