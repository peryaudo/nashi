// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_other_fields(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("unrelated", ["Content-Type": "text/plain", "Set-Cookie": "a=1"], "https://www.example.com/dir/page"),
        ("no_path", ["Set-Cookie": "a=1"], "http://example.com"),
        ("file", ["Set-Cookie": "a=1"], "file:///tmp/x")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_domains", cookies.map { $0.domain })
        r.record(label + "_paths", cookies.map { $0.path })
    }
}
