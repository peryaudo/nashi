// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func recordArchive(_ formatter: DateFormatter, label: String, into r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.outputFormat = .xml
    archiver.encode(formatter, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()

    // Preserve XML scalar kinds and keep the XML UID dictionaries as ordinary dictionaries.
    let xml = String(decoding: archiver.encodedData, as: UTF8.self)
        .replacingOccurrences(of: "<key>CF$UID</key>", with: "<key>probeUID</key>")
        .replacingOccurrences(of: "<integer>", with: "<string>integer:")
        .replacingOccurrences(of: "</integer>", with: "</string>")
        .replacingOccurrences(of: "<real>", with: "<string>real:")
        .replacingOccurrences(of: "</real>", with: "</string>")
        .replacingOccurrences(of: "<true/>", with: "<string>boolean:true</string>")
        .replacingOccurrences(of: "<false/>", with: "<string>boolean:false</string>")

    func index(_ value: Any) -> Int? {
        guard let fields = value as? [String: Any],
              let uid = fields["probeUID"] as? String,
              uid.hasPrefix("integer:") else { return nil }
        return Int(uid.dropFirst("integer:".count))
    }

    guard let plist = try? PropertyListSerialization.propertyList(from: Data(xml.utf8), options: [], format: nil),
          let archive = plist as? [String: Any],
          let objects = archive["$objects"] as? [Any],
          let top = archive["$top"] as? [String: Any],
          let rootReference = top[NSKeyedArchiveRootObjectKey],
          let rootIndex = index(rootReference),
          objects.indices.contains(rootIndex),
          let root = objects[rootIndex] as? [String: Any] else {
        r.record(label + ".read", false)
        return
    }

    func describe(_ value: Any, visited: Set<Int>) -> Any {
        if let reference = index(value), objects.indices.contains(reference) {
            if visited.contains(reference) { return ["reference": "cycle"] }
            return ["reference": describe(objects[reference], visited: visited.union([reference]))]
        }
        if let fields = value as? [String: Any] {
            return ["dictionary": fields.mapValues { describe($0, visited: visited) }]
        }
        if let elements = value as? [Any] {
            return ["array": elements.map { describe($0, visited: visited) }]
        }
        if let data = value as? Data { return ["data": data.base64EncodedString()] }
        if let date = value as? Date { return ["date": date.timeIntervalSinceReferenceDate] }
        guard let scalar = value as? String else { return "unrecognized scalar" }
        if let number = scalar.split(separator: ":", maxSplits: 1).last {
            if scalar.hasPrefix("integer:"), let integer = Int64(number) {
                return ["integer": integer]
            }
            if scalar.hasPrefix("real:"), let real = Double(number), real.isFinite {
                return ["real": real]
            }
        }
        if scalar == "boolean:true" { return ["boolean": true] }
        if scalar == "boolean:false" { return ["boolean": false] }
        return ["string": scalar]
    }

    r.record(label + ".read", true)
    r.record(label + ".keys", root.keys.sorted())
    r.record(label + ".root", describe(root, visited: [rootIndex]))
}

func probe_Foundation_DateFormatter_coding_keyed_archive_layout(_ r: Recorder) {
    recordArchive(DateFormatter(), label: "fresh", into: r)

    let formatter = DateFormatter()
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(secondsFromGMT: 19_800)!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    formatter.locale = locale
    formatter.calendar = calendar
    formatter.timeZone = zone
    formatter.dateStyle = .long
    formatter.timeStyle = .short
    formatter.dateFormat = "MMMM d, h a"
    formatter.isLenient = true
    formatter.monthSymbols = (1...12).map { "Month " + String($0) }
    formatter.amSymbol = "before noon"
    formatter.pmSymbol = "after noon"
    recordArchive(formatter, label: "explicit", into: r)
}
