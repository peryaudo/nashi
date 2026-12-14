// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_alternative_secure_proxy(_ r: Recorder) {
    let value = URLProtectionSpace(proxyHost: "example.com", port: 9090,
        type: NSURLProtectionSpaceHTTPSProxy, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPDigest)
    r.record("receivesCredentialSecurely", value.receivesCredentialSecurely)
}
