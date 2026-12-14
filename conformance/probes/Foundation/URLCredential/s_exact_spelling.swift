// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_exact_spelling(_ r: Recorder) {
    let value = URLProtectionSpace(host: "Example.COM", port: 443,
        protocol: "HTTPS", realm: " café ", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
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
