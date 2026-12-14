// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_secure_HTTPSProxy_HTTPDigest(_ r: Recorder) {
    let value = URLProtectionSpace(proxyHost: "example.com", port: 443,
        type: NSURLProtectionSpaceHTTPSProxy, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPDigest)
    r.record("receivesCredentialSecurely", value.receivesCredentialSecurely)
}
