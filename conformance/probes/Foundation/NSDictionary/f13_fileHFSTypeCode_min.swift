// SPDX-License-Identifier: Apache-2.0
// F13: fileHFSTypeCode() as FourCharCode where its key holds the lowest UInt32: the answer.
import Foundation
import ProbeKit

/// A file-attribute dictionary that holds one HFS code under its key.
private func attributes(_ key: FileAttributeKey, _ code: UInt32) -> NSDictionary {
    NSDictionary(object: NSNumber(value: code), forKey: NSString(string: key.rawValue))
}

func probe_Foundation_NSDictionary_f13_fileHFSTypeCode_min(_ r: Recorder) {
    let answer: FourCharCode = attributes(FileAttributeKey.hfsTypeCode, UInt32.min).fileHFSTypeCode()
    r.record("answer", answer)
}
