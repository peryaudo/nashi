// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_distinguished_names_ServerTrust(_ r: Recorder) {
    let value = URLProtectionSpace(host: "example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodServerTrust)
    r.record("nameLengths", value.distinguishedNames?.map { $0.count })
}
