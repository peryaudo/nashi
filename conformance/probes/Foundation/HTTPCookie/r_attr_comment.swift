// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_attr_comment(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("input0", ["Set-Cookie": "a=1; Comment=c"], "https://www.example.com/dir/page"),
        ("input1", ["Set-Cookie": "a=1; comment=c"], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_comment", cookies.map { $0.comment as Any? ?? NSNull() })
    }
}
