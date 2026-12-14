// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_combined(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("plain", ["Set-Cookie": "a=1, b=2"], "https://www.example.com/dir/page"),
        ("expires", ["Set-Cookie": "a=1; Expires=Wed, 21 Oct 2037 07:28:00 GMT, b=2"], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_names", cookies.map { $0.name })
    }
}
