// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_secure_coding(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let original = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: 12, textEncodingName: "utf-8")
    r.record("supportsSecureCoding", URLResponse.supportsSecureCoding)
    do {
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        archiver.encode(original, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()
        let data = archiver.encodedData
        let archive = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        let objects = (archive as? [String: Any])?["$objects"] as? [Any]
        let keys = objects?.compactMap { object -> [String]? in
            guard let dictionary = object as? [String: Any], dictionary["$class"] != nil else { return nil }
            return dictionary.keys.sorted()
        }
        r.record("objectKeys", keys?.sorted { $0.lexicographicallyPrecedes($1) })
        guard let copy = try NSKeyedUnarchiver.unarchivedObject(ofClass: URLResponse.self, from: data) else {
            r.record("decoded", false)
            return
        }
        r.record("decoded", true)
        r.record("url", copy.url?.absoluteString)
        r.record("mime", copy.mimeType)
        r.record("length", copy.expectedContentLength)
        r.record("encoding", copy.textEncodingName)
        r.record("filename", copy.suggestedFilename)
    } catch {
        let problem = error as NSError
        r.record("errorDomain", problem.domain)
        r.record("errorCode", problem.code)
    }
}
