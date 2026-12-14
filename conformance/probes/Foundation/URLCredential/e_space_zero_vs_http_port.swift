// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_e_space_zero_vs_http_port(_ r: Recorder) {
    let lhs = URLProtectionSpace(host: "example.com", port: 0,
        protocol: NSURLProtectionSpaceHTTP, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    let rhs = URLProtectionSpace(host: "example.com", port: 80,
        protocol: NSURLProtectionSpaceHTTP, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    r.record("equal", lhs == rhs)
    r.record("isEqual", lhs.isEqual(rhs))
    r.record("sameHashWhenEqual", lhs == rhs ? lhs.hash == rhs.hash : nil)
}
