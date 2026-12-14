// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_archive_secure_nested(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    let date = Date(timeIntervalSinceReferenceDate: 123)
    let bytes = Data([3, 1, 4])
    let nested: [String: [Any]] = ["items": [date, ["bytes": bytes]]]
    URLProtocol.setProperty(nested as NSDictionary, forKey: "archive-item", in: request)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: request, requiringSecureCoding: true)
        r.record("archived", true)
        let reader = try NSKeyedUnarchiver(forReadingFrom: data)
        reader.requiresSecureCoding = true
        reader.decodingFailurePolicy = .setErrorAndReturn
        let decoded = reader.decodeObject(of: [
            NSMutableURLRequest.self, NSURLRequest.self, NSURL.self, NSString.self,
            NSDictionary.self, NSArray.self, NSNumber.self, NSData.self, NSDate.self
        ], forKey: NSKeyedArchiveRootObjectKey) as? NSURLRequest
        reader.finishDecoding()
        r.record("decoded", decoded != nil)
        r.record("decodeError", reader.error.map { ($0 as NSError).code })
        let stored = decoded.flatMap { URLProtocol.property(forKey: "archive-item", in: $0 as URLRequest) }
        let items = (stored as? [String: [Any]])?["items"]
        r.record("count", items?.count)
        r.record("date", (items?.first as? Date)?.timeIntervalSinceReferenceDate)
        let storedBytes = (items?.dropFirst().first as? [String: Data])?["bytes"]
        r.record("bytes", storedBytes.map { Array($0) })
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
