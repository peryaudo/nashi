// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_secure_SOCKSProxy_HTTPBasic(_ r: Recorder) {
    let value = URLProtectionSpace(proxyHost: "example.com", port: 443,
        type: NSURLProtectionSpaceSOCKSProxy, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    r.record("receivesCredentialSecurely", value.receivesCredentialSecurely)
}
