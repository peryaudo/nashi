// SPDX-License-Identifier: Apache-2.0
// F13: the answers of both HFS accessors passed to a function of a FourCharCode parameter: the four bytes it receives.
import Foundation
import ProbeKit

/// A file-attribute dictionary that holds one HFS code under its key.
private func attributes(_ key: FileAttributeKey, _ code: UInt32) -> NSDictionary {
    NSDictionary(object: NSNumber(value: code), forKey: NSString(string: key.rawValue))
}

/// The four bytes of a code, the highest first.
private func bytes(_ code: FourCharCode) -> [Int] {
    [24, 16, 8, 0].map { Int((code >> UInt32($0)) & 0xFF) }
}

func probe_Foundation_NSDictionary_f13_fourcharcode_argument_other(_ r: Recorder) {
    r.record("type", bytes(attributes(FileAttributeKey.hfsTypeCode, 0x8000_0000).fileHFSTypeCode()))
    r.record("creator", bytes(attributes(FileAttributeKey.hfsCreatorCode, 0x7A79_7877).fileHFSCreatorCode()))
}
