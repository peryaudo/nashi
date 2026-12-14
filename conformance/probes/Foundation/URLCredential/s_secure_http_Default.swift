// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_secure_http_Default(_ r: Recorder) {
    let value = URLProtectionSpace(host: "example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTP, realm: "r", authenticationMethod: NSURLAuthenticationMethodDefault)
    r.record("receivesCredentialSecurely", value.receivesCredentialSecurely)
}
