// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// The XML property list element of one archived value; an object reference is only named "reference".
private func element_archive_keys_configured(_ value: Any) -> String {
    guard let data = try? PropertyListSerialization.data(fromPropertyList: [value], format: .xml, options: 0),
          let text = String(data: data, encoding: .utf8),
          let open = text.range(of: "<array>"),
          let close = text.range(of: "</array>", options: .backwards)
    else { return "unwritable" }
    let inner = text[open.upperBound..<close.lowerBound].filter { $0 != "\n" && $0 != "\t" }
    return inner.contains("CF$UID") ? "reference" : inner
}

func probe_Foundation_DateComponentsFormatter_archive_keys_configured(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    f.zeroFormattingBehavior = .pad
    f.maximumUnitCount = 2
    f.allowsFractionalUnits = true
    f.collapsesLargestUnit = true
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 86400)
    f.formattingContext = .standalone
    var entries: [String: String] = [:]
    var hasClassName = false
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false),
       let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
       let archive = plist as? [String: Any],
       let objects = archive["$objects"] as? [Any], objects.count > 1,
       let rootObject = objects[1] as? [String: Any] {
        for (key, value) in rootObject where key != "$class" {
            entries[key] = element_archive_keys_configured(value)
        }
        hasClassName = objects.contains { ($0 as? [String: Any])?["$classname"] as? String == "NSDateComponentsFormatter" }
    }
    r.record("entries", entries)
    r.record("hasClassName", hasClassName)
}
