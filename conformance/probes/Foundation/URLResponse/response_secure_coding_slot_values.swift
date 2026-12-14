// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_response_secure_coding_slot_values(_ r: Recorder) {
    func recordSlots(_ label: String, _ response: URLResponse) {
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        archiver.outputFormat = .xml
        archiver.encode(response, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()

        // Treat UIDs and scalar types as plist dictionaries so their roles survive parsing.
        let xml = String(decoding: archiver.encodedData, as: UTF8.self)
            .replacingOccurrences(of: "<key>CF$UID</key>", with: "<key>probeUID</key>")
            .replacingOccurrences(of: "<integer>", with: "<dict><key>integer</key><string>")
            .replacingOccurrences(of: "</integer>", with: "</string></dict>")
            .replacingOccurrences(of: "<real>", with: "<dict><key>real</key><string>")
            .replacingOccurrences(of: "</real>", with: "</string></dict>")
            .replacingOccurrences(of: "<true/>", with: "<dict><key>boolean</key><string>true</string></dict>")
            .replacingOccurrences(of: "<false/>", with: "<dict><key>boolean</key><string>false</string></dict>")
        guard let plist = try? PropertyListSerialization.propertyList(from: Data(xml.utf8), options: [], format: nil),
              let archive = plist as? [String: Any],
              let objects = archive["$objects"] as? [Any],
              let top = archive["$top"] as? [String: Any],
              let root = top[NSKeyedArchiveRootObjectKey] else {
            r.record(label, "missing archive root or object table")
            return
        }

        func index(of value: Any) -> Int? {
            let marker = (value as? [String: [String: String]])?["probeUID"]?["integer"]
            return marker.flatMap { Int($0) }
        }

        func describe(_ value: Any, at path: String, seen: Set<Int>) {
            if let index = index(of: value) {
                if index == 0 {
                    r.record(path, ["type": "nullReference"])
                } else if objects.indices.contains(index), !seen.contains(index) {
                    describe(objects[index], at: path + ".reference", seen: seen.union([index]))
                } else {
                    r.record(path, ["type": "invalidOrCyclicReference"])
                }
                return
            }
            if let fields = value as? [String: Any] {
                if let scalar = fields as? [String: String], scalar.count == 1,
                   let pair = scalar.first, ["integer", "real", "boolean"].contains(pair.key) {
                    r.record(path, ["type": pair.key, "value": pair.value])
                    return
                }
                r.record(path, ["type": "dictionary"])
                // Dictionary archives pair the keys and values by index. Record by key.
                if let keys = fields["NS.keys"] as? [Any], let values = fields["NS.objects"] as? [Any],
                   keys.count == values.count {
                    for (key, entry) in zip(keys, values) {
                        guard let index = index(of: key), objects.indices.contains(index),
                              let name = objects[index] as? String else {
                            r.record(path + ".invalidKey", true)
                            return
                        }
                        describe(entry, at: path + ".entry." + name, seen: seen)
                    }
                    for key in fields.keys.sorted() where key != "NS.keys" && key != "NS.objects" {
                        describe(fields[key]!, at: path + "." + key, seen: seen)
                    }
                    return
                }
                for key in fields.keys.sorted() {
                    describe(fields[key]!, at: path + "." + key, seen: seen)
                }
            } else if let strings = value as? [String] {
                r.record(path, ["type": "stringArray", "value": strings] as [String: Any])
            } else if let string = value as? String {
                r.record(path, ["type": "string", "value": string])
            } else if let data = value as? Data {
                r.record(path, ["type": "data", "value": data.base64EncodedString()])
            } else {
                r.record(path, ["type": "unexpectedPlistValue"])
            }
        }

        describe(root, at: label, seen: [])
    }

    let url = URL(string: "https://example.com/a/archive")!
    recordSlots("plainNegative", URLResponse(url: url, mimeType: "application/json",
                                              expectedContentLength: -1, textEncodingName: "iso-8859-1"))
    recordSlots("plainLarge", URLResponse(url: url, mimeType: "text/plain",
                                           expectedContentLength: 4_294_967_299, textEncodingName: "utf-8"))
    if let response = HTTPURLResponse(url: url, statusCode: 206, httpVersion: "HTTP/1.1",
                                      headerFields: ["X-Probe": "archive"]) {
        recordSlots("httpWithHeader", response)
    }
    if let response = HTTPURLResponse(url: url, statusCode: 204, httpVersion: "HTTP/1.0", headerFields: [:]) {
        recordSlots("httpEmptyHeaders", response)
    }
}
