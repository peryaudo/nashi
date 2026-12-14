// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_host_scheme_comparison(_ r: Recorder) {
    let schemes: [(String, String?)] = [
        ("http", NSURLProtectionSpaceHTTP), ("nil", nil), ("uppercase", "HTTP"), ("unknown", "x-example"),
    ]
    let spaces = schemes.map { label, scheme in
        let space = URLProtectionSpace(host: "example.com", port: 80, protocol: scheme,
            realm: "private", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
        r.record(label + "Protocol", space.protocol)
        return (label, space)
    }
    for (index, (leftLabel, left)) in spaces.enumerated() {
        for (rightLabel, right) in spaces.dropFirst(index + 1) {
            r.record(leftLabel + "_" + rightLabel + "_equal", left == right)
        }
    }
}
