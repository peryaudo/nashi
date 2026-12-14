// SPDX-License-Identifier: Apache-2.0
// F13: fileHFSCreatorCode() as OSType where its key holds the highest UInt32: the answer.
import Foundation
import ProbeKit

/// A file-attribute dictionary that holds one HFS code under its key.
private func attributes(_ key: FileAttributeKey, _ code: UInt32) -> NSDictionary {
    NSDictionary(object: NSNumber(value: code), forKey: NSString(string: key.rawValue))
}

func probe_Foundation_NSDictionary_f13_fileHFSCreatorCode_max(_ r: Recorder) {
    let answer: OSType = attributes(FileAttributeKey.hfsCreatorCode, UInt32.max).fileHFSCreatorCode()
    r.record("answer", answer)
}
