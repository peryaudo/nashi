// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_appendingPathExtension_h_trailing_dot(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func ostr(_ s: String?) -> [String: Any] { guard let s else { return ["nil": true] }; return ["nil": false, "value": s] }
    r.record("appendingPathExtension", ostr(ns("/var/a.").appendingPathExtension("png")))
}
