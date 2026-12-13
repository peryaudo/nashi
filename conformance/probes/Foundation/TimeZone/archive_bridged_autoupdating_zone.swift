// SPDX-License-Identifier: Apache-2.0
// U32.
import Foundation
import ProbeKit

private func archiveZone(_ r: Recorder, _ zone: NSTimeZone) {
    let data = try! NSKeyedArchiver.archivedData(withRootObject: zone, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    let xml = String(
        data: try! PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0),
        encoding: .utf8)!
    // A zone file's bytes are the host's data: record only whether there are any.
    var parts = xml.components(separatedBy: "<data>")
    for index in parts.indices.dropFirst() {
        let pieces = parts[index].components(separatedBy: "</data>")
        let body = pieces[0].filter { !$0.isWhitespace }
        parts[index] = (body.isEmpty ? "empty" : "bytes") + "</data>" + pieces.dropFirst().joined(separator: "</data>")
    }
    r.record("xml", parts.joined(separator: "<data>"))
    let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSTimeZone.self, from: data)!
    r.record("name", back.name)
    r.record("equalsOriginal", back.isEqual(to: zone as TimeZone))
    r.record("equalsAutoupdating", (back as TimeZone) == TimeZone.autoupdatingCurrent)
}

func probe_Foundation_TimeZone_archive_bridged_autoupdating_zone(_ r: Recorder) {
    archiveZone(r, TimeZone.autoupdatingCurrent as NSTimeZone)
}
