// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// The XML property list element of one archived value; an object reference is only named "reference".
private func element_archive_keys_single_flags(_ value: Any) -> String {
    guard let data = try? PropertyListSerialization.data(fromPropertyList: [value], format: .xml, options: 0),
          let text = String(data: data, encoding: .utf8),
          let open = text.range(of: "<array>"),
          let close = text.range(of: "</array>", options: .backwards)
    else { return "unwritable" }
    let inner = text[open.upperBound..<close.lowerBound].filter { $0 != "\n" && $0 != "\t" }
    return inner.contains("CF$UID") ? "reference" : inner
}

private func entries_archive_keys_single_flags(_ f: DateComponentsFormatter) -> [String: String] {
    var entries: [String: String] = [:]
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false),
       let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
       let archive = plist as? [String: Any],
       let objects = archive["$objects"] as? [Any], objects.count > 1,
       let rootObject = objects[1] as? [String: Any] {
        for (key, value) in rootObject where key != "$class" {
            entries[key] = element_archive_keys_single_flags(value)
        }
    }
    return entries
}

func probe_Foundation_DateComponentsFormatter_archive_keys_single_flags(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    f.allowsFractionalUnits = true
    r.record("allowsFractionalUnits", entries_archive_keys_single_flags(f))
    f.allowsFractionalUnits = false
    f.collapsesLargestUnit = true
    r.record("collapsesLargestUnit", entries_archive_keys_single_flags(f))
    f.collapsesLargestUnit = false
    f.includesApproximationPhrase = true
    r.record("includesApproximationPhrase", entries_archive_keys_single_flags(f))
    f.includesApproximationPhrase = false
    f.includesTimeRemainingPhrase = true
    r.record("includesTimeRemainingPhrase", entries_archive_keys_single_flags(f))
    f.includesTimeRemainingPhrase = false
}
