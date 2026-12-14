// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_response_secure_coding_slots(_ r: Recorder) {
    func recordArchive(_ label: String, _ response: URLResponse?) {
        guard let response else {
            r.record(label, ["error": "response initialization failed"])
            return
        }
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        archiver.outputFormat = .xml
        archiver.encode(response, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()

        // Preserve UID markers and numeric element types through plist parsing.
        // The numeric text also preserves integers wider than JSON's exact range.
        let xml = String(decoding: archiver.encodedData, as: UTF8.self)
            .replacingOccurrences(of: "<key>CF$UID</key>", with: "<key>probeArchiveUID</key>")
            .replacingOccurrences(of: "<integer>", with: "<dict><key>probeInteger</key><string>")
            .replacingOccurrences(of: "</integer>", with: "</string></dict>")
            .replacingOccurrences(of: "<real>", with: "<dict><key>probeReal</key><string>")
            .replacingOccurrences(of: "</real>", with: "</string></dict>")
            .replacingOccurrences(of: "<true/>", with: "<dict><key>probeBoolean</key><string>true</string></dict>")
            .replacingOccurrences(of: "<false/>", with: "<dict><key>probeBoolean</key><string>false</string></dict>")
        guard let plist = try? PropertyListSerialization.propertyList(from: Data(xml.utf8),
                                                                       options: [], format: nil),
              let archive = plist as? [String: Any],
              let objects = archive["$objects"] as? [Any],
              let top = archive["$top"] as? [String: Any],
              let root = top[NSKeyedArchiveRootObjectKey] else {
            r.record(label, ["error": "missing archive object table or root"])
            return
        }

        func uid(_ value: Any) -> Int? {
            guard let dictionary = value as? [String: Any], dictionary.count == 1,
                  let marker = dictionary["probeArchiveUID"] as? [String: String],
                  let index = marker["probeInteger"] else { return nil }
            return Int(index)
        }

        func describe(_ value: Any, visited: Set<Int> = []) -> [String: Any] {
            if let index = uid(value) {
                if index == 0 { return ["type": "nullReference"] }
                guard objects.indices.contains(index), !visited.contains(index) else {
                    return ["type": "invalidOrCyclicReference"]
                }
                return ["type": "reference", "value": describe(objects[index], visited: visited.union([index]))]
            }
            if let dictionary = value as? [String: Any] {
                if dictionary.count == 1 {
                    if let integer = dictionary["probeInteger"] as? String {
                        return ["type": "integer", "value": integer]
                    }
                    if let real = dictionary["probeReal"] as? String {
                        return ["type": "real", "value": real]
                    }
                    if let boolean = dictionary["probeBoolean"] as? String {
                        return ["type": "boolean", "value": boolean == "true"]
                    }
                }
                var slots = dictionary
                // NSDictionary encodes paired key and value arrays in enumeration order.
                if let keys = slots["NS.keys"] as? [Any], let values = slots["NS.objects"] as? [Any],
                   keys.count == values.count {
                    var entries: [String: Any] = [:]
                    for (key, value) in zip(keys, values) {
                        guard let index = uid(key), objects.indices.contains(index),
                              let string = objects[index] as? String else { break }
                        entries[string] = describe(value, visited: visited)
                    }
                    if entries.count == keys.count {
                        slots.removeValue(forKey: "NS.keys")
                        slots.removeValue(forKey: "NS.objects")
                        let fields = slots.mapValues { describe($0, visited: visited) }
                        return ["type": "dictionary", "slots": fields, "entries": entries]
                    }
                }
                return ["type": "dictionary", "slots": slots.mapValues { describe($0, visited: visited) }]
            }
            if let array = value as? [Any] {
                return ["type": "array", "value": array.map { describe($0, visited: visited) }]
            }
            if let string = value as? String { return ["type": "string", "value": string] }
            if let data = value as? Data { return ["type": "data", "value": data.base64EncodedString()] }
            return ["type": "unexpectedPlistValue"]
        }

        r.record(label, describe(root))
    }

    let url = URL(string: "https://example.com/a/archive")!
    recordArchive("plainNegative", URLResponse(url: url, mimeType: "application/json",
                                                expectedContentLength: -1, textEncodingName: "iso-8859-1"))
    recordArchive("plainLarge", URLResponse(url: url, mimeType: "text/plain",
                                             expectedContentLength: 4_294_967_299, textEncodingName: "utf-8"))
    recordArchive("httpWithHeaders", HTTPURLResponse(url: url, statusCode: 206, httpVersion: "HTTP/1.1",
                                                      headerFields: ["Content-Length": "42", "X-Probe": "archive"]))
    recordArchive("httpEmptyHeaders", HTTPURLResponse(url: url, statusCode: 204, httpVersion: "HTTP/1.0",
                                                       headerFields: [:]))
}
