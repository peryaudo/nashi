// SPDX-License-Identifier: Apache-2.0
// A2: an archiver from init(forWritingWith:) of a new NSMutableData, after encode(1, forKey: "n")
// and finishEncoding(): whether the mutable data was written (its length greater than zero),
// whether it equals encodedData, and the format PropertyListSerialization reports of it (D16,
// D17).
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

func probe_Foundation_NSCoding_a2_forwritingwith_encodes(_ r: Recorder) {
    let mutable = NSMutableData()
    let archiver = NSKeyedArchiver(forWritingWith: mutable)
    archiver.encode(Int(1), forKey: "n")
    archiver.finishEncoding()
    let written = mutable as Data
    r.record("length_positive", written.count > 0)
    r.record("equals_encoded_data", written == archiver.encodedData)
    var format = PropertyListSerialization.PropertyListFormat.openStep
    let plist = try? PropertyListSerialization.propertyList(from: written, options: [], format: &format)
    r.record("is_property_list", plist != nil)
    let name: String? = plist == nil ? nil : formatName(format)
    r.record("format", name)
}
