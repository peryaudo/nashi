// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_proxy_https_port_8080(_ r: Recorder) {
    let value = URLProtectionSpace(proxyHost: "proxy.example.com", port: 8080,
        type: NSURLProtectionSpaceHTTPSProxy, realm: nil, authenticationMethod: nil)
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
