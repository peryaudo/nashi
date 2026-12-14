// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_alternative_proxy_space(_ r: Recorder) {
    let original = URLProtectionSpace(proxyHost: "example.com", port: 0,
        type: NSURLProtectionSpaceHTTPSProxy, realm: nil, authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    do {
        let archive = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        r.record("archived", true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: URLProtectionSpace.self, from: archive)
        r.record("decoded", decoded != nil)
        if let value = decoded {
            r.record("host", value.host)
            r.record("port", value.port)
            r.record("protocol", value.protocol)
            r.record("realm", value.realm)
            r.record("authenticationMethod", value.authenticationMethod)
            r.record("proxyType", value.proxyType)
            r.record("isProxy", value.isProxy())
            r.record("receivesCredentialSecurely", value.receivesCredentialSecurely)
            r.record("distinguishedNameLengths", value.distinguishedNames?.map { $0.count })
            r.record("equal", value == original)
        }
    } catch {
        let failure = error as NSError
        r.record("errorDomain", failure.domain)
        r.record("errorCode", failure.code)
    }
}
