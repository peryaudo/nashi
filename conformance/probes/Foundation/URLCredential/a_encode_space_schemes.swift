// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_encode_space_schemes(_ r: Recorder) {
    let hostSchemes = [
        NSURLProtectionSpaceHTTP, NSURLProtectionSpaceHTTPS, NSURLProtectionSpaceFTP,
    ]
    let proxySchemes = [
        NSURLProtectionSpaceHTTPProxy, NSURLProtectionSpaceHTTPSProxy,
        NSURLProtectionSpaceFTPProxy, NSURLProtectionSpaceSOCKSProxy,
    ]
    let hosts = hostSchemes.map { scheme in
        ("host." + scheme, URLProtectionSpace(host: "archive.example.com", port: 8080,
            protocol: scheme, realm: "members", authenticationMethod: NSURLAuthenticationMethodHTTPBasic))
    }
    let proxies = proxySchemes.map { scheme in
        ("proxy." + scheme, URLProtectionSpace(proxyHost: "proxy.example.com", port: 8080,
            type: scheme, realm: nil, authenticationMethod: NSURLAuthenticationMethodHTTPBasic))
    }
    let cases = hosts + proxies
    for (label, value) in cases {
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        value.encode(with: archiver)
        archiver.finishEncoding()

        let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
        unarchiver?.requiresSecureCoding = true
        unarchiver?.decodingFailurePolicy = .setErrorAndReturn
        let fields = unarchiver?.decodeObject(of: [NSDictionary.self, NSString.self, NSNumber.self],
            forKey: "__nsurlprotectionspace_proto_plist") as? NSDictionary
        unarchiver?.finishDecoding()

        r.record(label + ".hasFields", fields != nil)
        guard let fields else { continue }
        for key in fields.allKeys.compactMap({ $0 as? String }).sorted() {
            // Encode one field at a time so JSON preserves its scalar type without
            // relying on NSNumber identity or platform-specific bridging.
            guard let field = fields[key] else { continue }
            let encoded = try? JSONSerialization.data(withJSONObject: field,
                options: [.fragmentsAllowed, .sortedKeys])
            r.record(label + "." + key, encoded.flatMap { String(data: $0, encoding: .utf8) })
        }
    }
}
