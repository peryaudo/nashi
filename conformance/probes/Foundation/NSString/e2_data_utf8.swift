// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e2_data_utf8(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    let texts = ["abc", "\u{E9}", "\u{1F600}", ""]
    r.record("utf8", texts.map { dat(ns($0).data(using: NSUTF8StringEncoding)) })
}
