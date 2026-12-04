// SPDX-License-Identifier: Apache-2.0
// A6: outputFormat set to .xml and then to .binary on an archiver: the value read back, then
// whether encodedData is produced after encode(1, forKey: "n") and the format it reads as. The
// nearest input to .openStep, whose setter ended the process.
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

func probe_Foundation_NSCoding_a6_set_binary(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.outputFormat = .xml
    archiver.outputFormat = .binary
    r.record("read_back", formatName(archiver.outputFormat))
    archiver.encode(Int(1), forKey: "n")
    let data = archiver.encodedData
    r.record("length_positive", data.count > 0)
    var format = PropertyListSerialization.PropertyListFormat.openStep
    let readable = (try? PropertyListSerialization.propertyList(from: data, options: [], format: &format)) != nil
    r.record("readable", readable)
    r.record("format", formatName(format))
}
