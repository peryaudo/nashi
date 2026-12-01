// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_appendingPathExtension_optional_png(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func ostr(_ s: String?) -> [String: Any] { guard let s else { return ["nil": true] }; return ["nil": false, "value": s] }
    let v: String? = ns("/tmp/b").appendingPathExtension("png")
    r.record("appendingPathExtension", ostr(v))
}
