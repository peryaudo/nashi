// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_alternative_basic_distinguished_names(_ r: Recorder) {
    let value = URLProtectionSpace(host: "login.example.org", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    r.record("nameLengths", value.distinguishedNames?.map { $0.count })
}
