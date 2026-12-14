// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_d_alternative_space(_ r: Recorder) {
    let value = URLProtectionSpace(host: "login.example.org", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    r.record("containsHost", value.description.contains("login.example.org"))
}
