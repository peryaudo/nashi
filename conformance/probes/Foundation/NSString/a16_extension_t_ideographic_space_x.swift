// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a16_extension_t_ideographic_space_x(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func ostr(_ s: String?) -> [String: Any] { guard let s else { return ["nil": true] }; return ["nil": false, "units": s.utf16.map { Int($0) }] }
    r.record("result", ostr(ns("a").appendingPathExtension("t\u{3000}x")))
}
