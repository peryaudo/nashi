// SPDX-License-Identifier: Apache-2.0
// A6: as the public probe a6_set_binary, with the order of the two settings reversed (.binary, then .xml) and the Int 40 under "m".
import Foundation
import ProbeKit

private func formatName(_ format: PropertyListSerialization.PropertyListFormat) -> String {
    switch format {
    case .openStep: return "openStep"
    case .xml: return "xml"
    case .binary: return "binary"
    @unknown default: return "other"
    }
}

func probe_Foundation_NSCoding_a6_set_binary_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.outputFormat = .binary
    archiver.outputFormat = .xml
    r.record("read_back", formatName(archiver.outputFormat))
    archiver.encode(Int(40), forKey: "m")
    let data = archiver.encodedData
    var format = PropertyListSerialization.PropertyListFormat.openStep
    let readable = (try? PropertyListSerialization.propertyList(from: data, options: [], format: &format)) != nil
    r.record("readable", readable)
    r.record("format", formatName(format))
}
