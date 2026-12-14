// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_response_secure_coding_class_shapes(_ r: Recorder) {
    func recordArchiveShape(_ key: String, response: URLResponse) {
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        archiver.encode(response, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()

        guard let plist = try? PropertyListSerialization.propertyList(
            from: archiver.encodedData, options: [], format: nil
        ), let archive = plist as? [String: Any],
              let objects = archive["$objects"] as? [Any] else {
            r.record(key + ".readable", false)
            return
        }

        let dictionaries = objects.compactMap { $0 as? [String: Any] }
        let classes = dictionaries.compactMap { $0["$classname"] as? String }
        let keySets = dictionaries.filter { $0["$class"] != nil }.map { $0.keys.sorted() }
        r.record(key + ".classes", Set(classes).sorted())
        r.record(key + ".keySets", Set(keySets).sorted { $0.lexicographicallyPrecedes($1) })
    }

    let url = URL(string: "https://example.com/a/archive")!
    let plain = URLResponse(url: url, mimeType: "application/json",
                            expectedContentLength: 4_294_967_299, textEncodingName: "utf-8")
    recordArchiveShape("plain", response: plain)
    if let http = HTTPURLResponse(url: url, statusCode: 206, httpVersion: "HTTP/1.1",
                                  headerFields: ["X-Probe": "archive"]) {
        recordArchiveShape("http", response: http)
    } else {
        r.record("http.created", false)
    }
}
