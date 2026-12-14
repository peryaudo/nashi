// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_e_copy_space_class(_ r: Recorder) {
    let value = URLProtectionSpace(host: "example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    let copy = value.copy() as? URLProtectionSpace
    r.record("sameObject", copy === value)
    r.record("equal", copy == value)
    r.record("objectiveCClass", copy.map { NSStringFromClass(type(of: $0)) })
}
