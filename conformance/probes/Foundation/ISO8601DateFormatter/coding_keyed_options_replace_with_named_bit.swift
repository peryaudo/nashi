// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_coding_keyed_options_replace_with_named_bit(_ r: Recorder) {
    let formatter = ISO8601DateFormatter()
    formatter.timeZone = TimeZone(identifier: "Europe/Paris")!
    formatter.formatOptions = [.withFullDate]
    let writer = NSKeyedArchiver(requiringSecureCoding: false)
    formatter.encode(with: writer)
    writer.finishEncoding()

    do {
        guard var archive = try PropertyListSerialization.propertyList(
            from: writer.encodedData, options: [], format: nil
        ) as? [String: Any], var fields = archive["$top"] as? [String: Any] else {
            r.record("foundOptionsField", false)
            return
        }
        let candidates = fields.filter {
            ($0.value as? NSNumber)?.uint64Value == UInt64(formatter.formatOptions.rawValue)
        }
        guard candidates.count == 1, let key = candidates.first?.key else {
            r.record("foundOptionsField", false)
            return
        }
        r.record("foundOptionsField", true)
        let original = formatter.formatOptions.rawValue
        let alternate = original | ISO8601DateFormatter.Options.withTime.rawValue
        for (label, mask) in [("original", original), ("alternate", alternate)] {
            fields[key] = NSNumber(value: mask)
            archive["$top"] = fields
            let data = try PropertyListSerialization.data(fromPropertyList: archive, format: .binary, options: 0)
            let reader = try NSKeyedUnarchiver(forReadingFrom: data)
            reader.decodingFailurePolicy = .setErrorAndReturn
            let decoded = ISO8601DateFormatter(coder: reader)
            reader.finishDecoding()
            if let error = reader.error {
                let failure = error as NSError
                r.record(label + "Error", ["domain": failure.domain, "code": failure.code])
            } else {
                r.record(label + "Decoded", decoded != nil)
                r.record(label + "Zone", decoded?.timeZone?.identifier)
                r.record(label + "Options", decoded?.formatOptions.rawValue)
            }
        }
    } catch {
        let failure = error as NSError
        r.record("setupError", ["domain": failure.domain, "code": failure.code])
    }
}
