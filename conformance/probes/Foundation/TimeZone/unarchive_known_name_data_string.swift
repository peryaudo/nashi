// SPDX-License-Identifier: Apache-2.0
// U43: a known name in an archive whose NS.data refers to a string.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_unarchive_known_name_data_string(_ r: Recorder) {
    let data = try! NSKeyedArchiver.archivedData(
        withRootObject: NSTimeZone(name: "Asia/Tokyo")!, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    var xml = String(
        data: try! PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0),
        encoding: .utf8)!
    // Both values are object references: point NS.data at the name string's object.
    func reference(after key: String) -> Range<String.Index>? {
        guard let keyRange = xml.range(of: "<key>\(key)</key>"),
              let open = xml.range(of: "<dict>", range: keyRange.upperBound..<xml.endIndex),
              xml[keyRange.upperBound..<open.lowerBound].allSatisfy({ $0.isWhitespace }),
              let close = xml.range(of: "</dict>", range: open.upperBound..<xml.endIndex)
        else { return nil }
        return open.lowerBound..<close.upperBound
    }
    guard let dataRange = reference(after: "NS.data"), let nameRange = reference(after: "NS.name") else {
        r.record("referencesFound", false)
        return
    }
    r.record("referencesFound", true)
    let nameReference = String(xml[nameRange])
    xml.replaceSubrange(dataRange, with: nameReference)
    r.record("dataRefersToName", reference(after: "NS.data").map { String(xml[$0]) } == nameReference)
    do {
        let zone = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSTimeZone.self, from: Data(xml.utf8))
        r.record("name", zone?.name)
        r.record("offset", zone?.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: 758635200)))
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
