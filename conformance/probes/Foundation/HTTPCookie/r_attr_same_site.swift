// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_attr_same_site(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("input0", ["Set-Cookie": "a=1; SameSite=Lax"], "https://www.example.com/dir/page"),
        ("input1", ["Set-Cookie": "a=1; SameSite=Strict"], "https://www.example.com/dir/page"),
        ("input2", ["Set-Cookie": "a=1; SameSite=None"], "https://www.example.com/dir/page"),
        ("input3", ["Set-Cookie": "a=1; samesite=Lax"], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_same_site", cookies.map { $0.sameSitePolicy?.rawValue as Any? ?? NSNull() })
    }
}
