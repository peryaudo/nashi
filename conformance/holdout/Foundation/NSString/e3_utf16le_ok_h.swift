// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e3_utf16le_ok_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    r.record("data", dat(ns("ok").data(using: NSUTF16LittleEndianStringEncoding)))
}
