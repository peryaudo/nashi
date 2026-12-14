// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_d_space(_ r: Recorder) {
    let value = URLProtectionSpace(host: "example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    r.record("containsHost", value.description.contains("example.com"))
}
