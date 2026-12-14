// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_secure_coding(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    guard let original = HTTPURLResponse(url: url, statusCode: 206, httpVersion: "HTTP/1.1", headerFields: ["Content-Type": "text/plain; charset=utf-8", "Content-Length": "12", "X-Test": "probe"]) else { r.record("created", false); return }
    r.record("supportsSecureCoding", HTTPURLResponse.supportsSecureCoding)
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
        guard let copy = try NSKeyedUnarchiver.unarchivedObject(ofClass: HTTPURLResponse.self, from: data) else {
            r.record("decoded", false)
            return
        }
        r.record("decoded", true)
        r.record("url", copy.url?.absoluteString)
        r.record("mime", copy.mimeType)
        r.record("length", copy.expectedContentLength)
        r.record("encoding", copy.textEncodingName)
        r.record("filename", copy.suggestedFilename)
        r.record("status", copy.statusCode)
        r.record("headers", copy.allHeaderFields as? [String: String])
    } catch {
        let problem = error as NSError
        r.record("errorDomain", problem.domain)
        r.record("errorCode", problem.code)
    }
}
