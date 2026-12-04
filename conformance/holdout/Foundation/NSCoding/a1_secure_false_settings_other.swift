// SPDX-License-Identifier: Apache-2.0
// A1: as the public probe a1_secure_false_settings, with className(for: NSNumber.self):
// requiresSecureCoding, allowsKeyedCoding, outputFormat and the instance's className(for:) of
// a new archiver from NSKeyedArchiver(requiringSecureCoding: false).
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

func probe_Foundation_NSCoding_a1_secure_false_settings_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    r.record("requires_secure_coding", archiver.requiresSecureCoding)
    r.record("allows_keyed_coding", archiver.allowsKeyedCoding)
    r.record("output_format", formatName(archiver.outputFormat))
    r.record("instance_class_name_for_nsnumber", archiver.className(for: NSNumber.self))
}
