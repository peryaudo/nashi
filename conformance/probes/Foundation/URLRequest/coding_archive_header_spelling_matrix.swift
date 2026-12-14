// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_archive_header_spelling_matrix(_ r: Recorder) {
    func observe(_ request: NSMutableURLRequest) -> [String: Any] {
        var result: [String: Any] = ["public": request.allHTTPHeaderFields ?? [:]]
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        archiver.outputFormat = .xml
        archiver.encode(request, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()

        // Rename the XML reference key so the property list reader exposes the index as a dictionary.
        let xml = String(decoding: archiver.encodedData, as: UTF8.self)
            .replacingOccurrences(of: "<key>CF$UID</key>", with: "<key>objectIndex</key>")
        guard let archive = (try? PropertyListSerialization.propertyList(
            from: Data(xml.utf8), options: [], format: nil
        )) as? [String: Any], let objects = archive["$objects"] as? [Any] else {
            result["archiveStatus"] = "missing object table"
            return result
        }

        func resolve(_ value: Any) -> Any {
            guard let reference = value as? [String: Int], let index = reference["objectIndex"],
                  objects.indices.contains(index) else { return value }
            return objects[index]
        }

        for case let dictionary as [String: Any] in objects {
            guard let keys = dictionary["NS.keys"] as? [Any],
                  let values = dictionary["NS.objects"] as? [Any] else { continue }
            var strings: [String: String] = [:]
            for (key, value) in zip(keys, values) {
                if let key = resolve(key) as? String, let value = resolve(value) as? String {
                    strings[key] = value
                }
            }
            guard let encoded = strings.removeValue(forKey: "__hhaa__") else { continue }
            result["outer"] = strings
            let bytes = Array(encoded.utf8)
            if bytes.starts(with: [13, 10, 13, 10]),
               let data = Data(base64Encoded: String(decoding: bytes.dropFirst(4), as: UTF8.self),
                               options: .ignoreUnknownCharacters),
               let payload = (try? PropertyListSerialization.propertyList(
                   from: data, options: [], format: nil
               )) as? [String: [String]] {
                result["payload"] = payload
            } else {
                result["archiveStatus"] = "unreadable header payload"
            }
            return result
        }
        result["archiveStatus"] = "missing header payload entry"
        return result
    }

    let fields = [
        "Accept", "Accept-Charset", "Accept-Encoding", "Accept-Language",
        "Authorization", "Cache-Control", "Connection", "Content-Disposition",
        "Content-Encoding", "Content-Length", "Content-Type", "Cookie", "Date",
        "Expect", "Host", "If-Modified-Since", "If-None-Match", "Origin",
        "Pragma", "Proxy-Authenticate", "Proxy-Authorization", "Range", "Referer",
        "TE", "Transfer-Encoding", "Upgrade", "User-Agent", "Via", "WWW-Authenticate",
        "X-Probe-Field"
    ]
    let url = URL(string: "https://example.com/headers")!
    for field in fields {
        let lower = field.lowercased()
        let mixed = lower.enumerated().map { index, letter in
            index.isMultiple(of: 2) ? letter.uppercased() : String(letter)
        }.joined()

        let firstLower = NSMutableURLRequest(url: url)
        firstLower.setValue("1", forHTTPHeaderField: lower)
        r.record(field + "_firstLower", observe(firstLower))

        let firstMixed = NSMutableURLRequest(url: url)
        firstMixed.setValue("1", forHTTPHeaderField: mixed)
        r.record(field + "_firstMixed", observe(firstMixed))

        let append = NSMutableURLRequest(url: url)
        append.setValue("1", forHTTPHeaderField: field)
        append.addValue("2", forHTTPHeaderField: mixed)
        r.record(field + "_appendMixed", observe(append))
    }
}
