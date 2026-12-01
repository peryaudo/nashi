// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p8_appendingPathExtension_nil_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func ext(_ s: String, _ e: String) -> [Any] {
        let v = ns(s).appendingPathExtension(e)
        return [v == nil, v ?? "<nil>"]
    }
    r.record("extensions_on_a", ["..", "/md", "m/", "m\td"].map { ext("doc", $0) })
    r.record("receivers_txt", ["//", "/x/", "x///", "~/", "~x/"].map { ext($0, "txt") })
}
