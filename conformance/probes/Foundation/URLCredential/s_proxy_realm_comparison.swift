// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_s_proxy_realm_comparison(_ r: Recorder) {
    let realms: [(String, String?)] = [("nil", nil), ("empty", ""), ("named", "private")]
    let spaces = realms.map { label, realm in
        let space = URLProtectionSpace(proxyHost: "proxy.example.com", port: 8080,
            type: NSURLProtectionSpaceHTTPProxy, realm: realm, authenticationMethod: nil)
        r.record(label + "Realm", space.realm)
        return (label, space)
    }
    for (index, (leftLabel, left)) in spaces.enumerated() {
        for (rightLabel, right) in spaces.dropFirst(index + 1) {
            let pair = leftLabel + "_" + rightLabel
            let equal = left == right
            r.record(pair + "_equal", equal)
            r.record(pair + "_sameHashWhenEqual", equal ? left.hash == right.hash : nil)
        }
    }
}
