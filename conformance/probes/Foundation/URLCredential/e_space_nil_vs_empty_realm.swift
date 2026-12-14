// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_e_space_nil_vs_empty_realm(_ r: Recorder) {
    let lhs = URLProtectionSpace(host: "example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: nil, authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    let rhs = URLProtectionSpace(host: "example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    r.record("equal", lhs == rhs)
    r.record("isEqual", lhs.isEqual(rhs))
    r.record("sameHashWhenEqual", lhs == rhs ? lhs.hash == rhs.hash : nil)
}
