// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_encode_space_methods(_ r: Recorder) {
    let methods = [
        NSURLAuthenticationMethodDefault, NSURLAuthenticationMethodHTTPBasic,
        NSURLAuthenticationMethodHTTPDigest, NSURLAuthenticationMethodHTMLForm,
        NSURLAuthenticationMethodNTLM, NSURLAuthenticationMethodNegotiate,
        NSURLAuthenticationMethodClientCertificate, NSURLAuthenticationMethodServerTrust,
    ]
    let cases = methods.map { method in
        (method, URLProtectionSpace(host: "archive.example.com", port: 443,
            protocol: NSURLProtectionSpaceHTTPS, realm: "members", authenticationMethod: method))
    }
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
