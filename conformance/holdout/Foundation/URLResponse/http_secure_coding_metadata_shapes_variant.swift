// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_secure_coding_metadata_shapes_variant(_ r: Recorder) {
    let url = URL(string: "https://example.org/b/transfer")!
    let contentTypes: [(String, String?)] = [
        ("absent", nil),
        ("mimeOnly", "text/css"),
        ("charsetOnly", "; charset=iso-8859-1"),
        ("mimeAndCharset", "text/css; charset=iso-8859-1"),
    ]
    let lengths: [(String, String?)] = [("noLength", nil), ("length", "37")]
    let versions: [(String, String?)] = [("noVersion", nil), ("version", "HTTP/1.0")]

    for (typeLabel, contentType) in contentTypes {
        for (lengthLabel, length) in lengths {
            var headers = ["X-Probe": "archive"]
            headers["Content-Type"] = contentType
            headers["Content-Length"] = length
            for (versionLabel, version) in versions {
                let key = [typeLabel, lengthLabel, versionLabel].joined(separator: ".")
                guard let response = HTTPURLResponse(url: url, statusCode: 200,
                                                     httpVersion: version, headerFields: headers) else {
                    r.record(key + ".created", false)
                    continue
                }

                let archiver = NSKeyedArchiver(requiringSecureCoding: true)
                archiver.encode(response, forKey: NSKeyedArchiveRootObjectKey)
                archiver.finishEncoding()
                guard let plist = try? PropertyListSerialization.propertyList(
                    from: archiver.encodedData, options: [], format: nil
                ), let archive = plist as? [String: Any],
                      let objects = archive["$objects"] as? [Any] else {
                    r.record(key + ".readable", false)
                    continue
                }

                // Compare archive structure without depending on object order or reference IDs.
                let dictionaries = objects.compactMap { $0 as? [String: Any] }
                let classes = dictionaries.compactMap { $0["$classname"] as? String }
                let keySets = dictionaries.filter { $0["$class"] != nil }.map { $0.keys.sorted() }
                r.record(key + ".classes", Set(classes).sorted())
                r.record(key + ".keySets", Set(keySets).sorted { $0.lexicographicallyPrecedes($1) })
            }
        }
    }
}
