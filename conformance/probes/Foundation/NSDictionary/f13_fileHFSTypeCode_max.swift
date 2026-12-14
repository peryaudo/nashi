// SPDX-License-Identifier: Apache-2.0
// F13: fileHFSTypeCode() as FourCharCode where its key holds the highest UInt32: the answer.
import Foundation
import ProbeKit

/// A file-attribute dictionary that holds one HFS code under its key.
private func attributes(_ key: FileAttributeKey, _ code: UInt32) -> NSDictionary {
    NSDictionary(object: NSNumber(value: code), forKey: NSString(string: key.rawValue))
}

func probe_Foundation_NSDictionary_f13_fileHFSTypeCode_max(_ r: Recorder) {
    let answer: FourCharCode = attributes(FileAttributeKey.hfsTypeCode, UInt32.max).fileHFSTypeCode()
    r.record("answer", answer)
}
