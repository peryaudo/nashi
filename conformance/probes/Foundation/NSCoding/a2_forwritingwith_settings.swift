// SPDX-License-Identifier: Apache-2.0
// A2: requiresSecureCoding, allowsKeyedCoding, outputFormat and the instance's className(for:
// NSString.self) of a new archiver from NSKeyedArchiver(forWritingWith: NSMutableData()).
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

func probe_Foundation_NSCoding_a2_forwritingwith_settings(_ r: Recorder) {
    let archiver = NSKeyedArchiver(forWritingWith: NSMutableData())
    r.record("requires_secure_coding", archiver.requiresSecureCoding)
    r.record("allows_keyed_coding", archiver.allowsKeyedCoding)
    r.record("output_format", formatName(archiver.outputFormat))
    r.record("instance_class_name_for_nsstring", archiver.className(for: NSString.self))
}
