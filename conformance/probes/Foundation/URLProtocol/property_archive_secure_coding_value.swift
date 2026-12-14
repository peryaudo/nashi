// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class URLProtocolArchiveSecureValue: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }

    let payload: Int

    init(payload: Int) {
        self.payload = payload
    }

    required init?(coder: NSCoder) {
        payload = coder.decodeInteger(forKey: "payload")
    }

    func encode(with coder: NSCoder) {
        coder.encode(payload, forKey: "payload")
    }
}

func probe_Foundation_URLProtocol_property_archive_secure_coding_value(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty(URLProtocolArchiveSecureValue(payload: 37), forKey: "archive-item", in: request)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: request, requiringSecureCoding: true)
        r.record("archived", true)
        let reader = try NSKeyedUnarchiver(forReadingFrom: data)
        reader.requiresSecureCoding = true
        reader.decodingFailurePolicy = .setErrorAndReturn
        let decoded = reader.decodeObject(of: [
            NSMutableURLRequest.self, NSURLRequest.self, NSURL.self, NSString.self,
            NSDictionary.self, NSArray.self, NSNumber.self, NSData.self,
            URLProtocolArchiveSecureValue.self
        ], forKey: NSKeyedArchiveRootObjectKey) as? NSURLRequest
        reader.finishDecoding()
        r.record("decoded", decoded != nil)
        r.record("decodeError", reader.error.map { ($0 as NSError).code })
        let stored = decoded.flatMap { URLProtocol.property(forKey: "archive-item", in: $0 as URLRequest) }
        r.record("present", stored != nil)
        r.record("payload", (stored as? URLProtocolArchiveSecureValue)?.payload)
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
