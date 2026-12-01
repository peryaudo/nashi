// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e2_data_utf8_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    let texts = ["Z", "\u{20AC}", "\u{1F44D}", "a\u{0}"]
    r.record("utf8", texts.map { dat(ns($0).data(using: NSUTF8StringEncoding)) })
}
