// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v7_boolValue_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["Yo", "tRUE", "5", "Tx", "z", "False", "No", "00", "+0", "-0", "  T", "+00009", "-00t", "0.0", "00.1", "20", "0Y", "\r\nt", "- y", "off", "\u{FF34}", "\u{FF11}"]
    r.record("texts", texts)
    r.record("boolValue", texts.map { ns($0).boolValue })
}
