// SPDX-License-Identifier: Apache-2.0
// A5: the archive of A4 with outputFormat = .xml set before the first encode: its first five bytes
// as text and the format PropertyListSerialization reports.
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

func probe_Foundation_NSCoding_a5_xml_prefix_format(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.outputFormat = .xml
    archiver.encode(Int(7), forKey: "n")
    archiver.encode(NSString(string: "s"), forKey: "o")
    archiver.finishEncoding()
    let data = archiver.encodedData
    r.record("prefix", String(decoding: data.prefix(5), as: UTF8.self))
    var format = PropertyListSerialization.PropertyListFormat.binary
    let readable = (try? PropertyListSerialization.propertyList(from: data, options: [], format: &format)) != nil
    r.record("readable", readable)
    r.record("format", formatName(format))
}
