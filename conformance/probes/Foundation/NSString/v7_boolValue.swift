// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v7_boolValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["Y", "y", "T", "t", "1", "9", "yes", "true", "YES", "N", "n", "F", "f", "no", "false", "0", "", "x", "  y", "-1", "+t", "0001", "-000y", "000", "0.5", "10", "01", "\ty", "\n1", "- 1", "on", "\u{FF39}"]
    r.record("texts", texts)
    r.record("boolValue", texts.map { ns($0).boolValue })
}
