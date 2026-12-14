// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_alternative_proxy(_ r: Recorder) {
    let value = URLProtectionSpace(proxyHost: "relay.example.org", port: 8888,
        type: NSURLProtectionSpaceHTTPSProxy, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    r.record("host", value.host)
    r.record("port", value.port)
    r.record("protocol", value.protocol)
    r.record("realm", value.realm)
    r.record("authenticationMethod", value.authenticationMethod)
    r.record("proxyType", value.proxyType)
    r.record("isProxy", value.isProxy())
    r.record("receivesCredentialSecurely", value.receivesCredentialSecurely)
    r.record("distinguishedNameLengths", value.distinguishedNames?.map { $0.count })
}
