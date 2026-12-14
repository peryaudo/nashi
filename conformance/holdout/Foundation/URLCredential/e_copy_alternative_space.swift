// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_e_copy_alternative_space(_ r: Recorder) {
    let value = URLProtectionSpace(proxyHost: "example.com", port: 443,
        type: NSURLProtectionSpaceHTTPSProxy, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    let copy = value.copy() as? URLProtectionSpace
    r.record("sameObject", copy === value)
    r.record("equal", copy == value)
    r.record("class", copy.map { String(describing: type(of: $0)) })
}
