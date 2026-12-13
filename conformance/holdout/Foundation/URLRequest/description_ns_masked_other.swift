// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_description_ns_masked_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    func mask(_ s: String) -> String {
        var out = ""
        var chars = Array(s)
        var i = 0
        while i < chars.count {
            if chars[i] == "0", i + 1 < chars.count, chars[i + 1] == "x" {
                out += "<addr>"
                i += 2
                while i < chars.count, chars[i].isHexDigit { i += 1 }
            } else {
                out.append(chars[i])
                i += 1
            }
        }
        chars = []
        return out
    }
    let n = NSURLRequest(url: u)
    r.record("description", mask(n.description))
}
