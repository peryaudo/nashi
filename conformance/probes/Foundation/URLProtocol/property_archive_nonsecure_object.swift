// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ArchiveNoncodingPlainProbeObject: NSObject {}

func probe_Foundation_URLProtocol_property_archive_nonsecure_object(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    URLProtocol.setProperty(ArchiveNoncodingPlainProbeObject(), forKey: "archive-item", in: request)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: request, requiringSecureCoding: false)
        r.record("archived", true)
        let reader = try NSKeyedUnarchiver(forReadingFrom: data)
        reader.requiresSecureCoding = false
        reader.decodingFailurePolicy = .setErrorAndReturn
        let decoded = reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSURLRequest
        reader.finishDecoding()
        r.record("decoded", decoded != nil)
        r.record("decodeError", reader.error.map { ($0 as NSError).code })
        let stored = decoded.flatMap { URLProtocol.property(forKey: "archive-item", in: $0 as URLRequest) }
        r.record("present", stored != nil)
        r.record("sameType", stored is ArchiveNoncodingPlainProbeObject)
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
