// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_unknown_method_http(_ r: Recorder) {
    let space = URLProtectionSpace(host: "example.com", port: 8080,
        protocol: NSURLProtectionSpaceHTTP, realm: "members", authenticationMethod: "UnknownMethod")
    r.record("authenticationMethod", space.authenticationMethod)
    r.record("receivesCredentialSecurely", space.receivesCredentialSecurely)
}
