// SPDX-License-Identifier: Apache-2.0
// A6: outputFormat = .openStep: the value read back, then whether encodedData is produced after
// encode(1, forKey: "n") and the format it reads as. May end the process.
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

func probe_Foundation_NSCoding_a6_openstep(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.outputFormat = .openStep
    r.record("read_back", formatName(archiver.outputFormat))
    archiver.encode(Int(1), forKey: "n")
    let data = archiver.encodedData
    r.record("length_positive", data.count > 0)
    var format = PropertyListSerialization.PropertyListFormat.binary
    let readable = (try? PropertyListSerialization.propertyList(from: data, options: [], format: &format)) != nil
    r.record("readable", readable)
    r.record("format", formatName(format))
}
