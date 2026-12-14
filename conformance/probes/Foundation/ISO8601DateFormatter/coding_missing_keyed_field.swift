// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_coding_missing_keyed_field(_ r: Recorder) {
    let formatter = ISO8601DateFormatter()
    formatter.timeZone = TimeZone(identifier: "Europe/Paris")!
    formatter.formatOptions = [.withFullDate]
    let writer = NSKeyedArchiver(requiringSecureCoding: false)
    formatter.encode(with: writer)
    writer.finishEncoding()

    do {
        guard var archive = try PropertyListSerialization.propertyList(
            from: writer.encodedData, options: [], format: nil
        ) as? [String: Any], let fields = archive["$top"] as? [String: Any] else {
            r.record("readFields", false)
            return
        }
        r.record("readFields", true)
        var results: [String: [String: Any]] = [:]
        for key in fields.keys.sorted() {
            var remaining = fields
            remaining.removeValue(forKey: key)
            archive["$top"] = remaining
            do {
                let data = try PropertyListSerialization.data(fromPropertyList: archive, format: .binary, options: 0)
                let reader = try NSKeyedUnarchiver(forReadingFrom: data)
                reader.decodingFailurePolicy = .setErrorAndReturn
                let decoded = ISO8601DateFormatter(coder: reader)
                reader.finishDecoding()
                if let error = reader.error {
                    let failure = error as NSError
                    results[key] = ["domain": failure.domain, "code": failure.code]
                } else {
                    results[key] = [
                        "decoded": decoded != nil,
                        "zone": decoded?.timeZone?.identifier as Any? ?? NSNull(),
                        "options": decoded?.formatOptions.rawValue as Any? ?? NSNull(),
                    ]
                }
            } catch {
                let failure = error as NSError
                results[key] = ["setupError": failure.domain, "code": failure.code]
            }
        }
        r.record("omissions", results)
    } catch {
        let failure = error as NSError
        r.record("setupError", ["domain": failure.domain, "code": failure.code])
    }
}
