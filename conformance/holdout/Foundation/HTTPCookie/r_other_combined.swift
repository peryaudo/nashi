// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_other_combined(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("plain", ["Set-Cookie": "c=3, d=4"], "https://www.example.com/dir/page"),
        ("expires", ["Set-Cookie": "c=3; Expires=Fri, 01 Jan 2038 00:00:00 GMT, d=4"], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_names", cookies.map { $0.name })
    }
}
