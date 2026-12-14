// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_attr_port(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("input0", ["Set-Cookie": "a=1; Port=\"80\""], "https://www.example.com/dir/page"),
        ("input1", ["Set-Cookie": "a=1; port=\"443\""], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_ports", cookies.map { $0.portList?.map(\.intValue) as Any? ?? NSNull() })
    }
}
