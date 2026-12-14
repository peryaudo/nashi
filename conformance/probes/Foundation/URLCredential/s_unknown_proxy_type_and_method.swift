// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_unknown_proxy_type_and_method(_ r: Recorder) {
    let inputs = [
        ("unknownType", "x-proxy", NSURLAuthenticationMethodHTTPBasic),
        ("unknownMethod", NSURLProtectionSpaceHTTPProxy, "x-authentication"),
        ("bothUnknown", "x-proxy", "x-authentication"),
    ]
    for (label, type, method) in inputs {
        let space = URLProtectionSpace(proxyHost: "proxy.example.com", port: 8080, type: type,
            realm: nil, authenticationMethod: method)
        r.record(label + "_proxyType", space.proxyType)
        r.record(label + "_authenticationMethod", space.authenticationMethod)
        r.record(label + "_receivesCredentialSecurely", space.receivesCredentialSecurely)
    }
}
