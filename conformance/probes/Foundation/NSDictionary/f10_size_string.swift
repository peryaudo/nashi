// SPDX-License-Identifier: Apache-2.0
// F10: fileSize() where the size key holds the string "12": the answer. May end the process.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_f10_size_string(_ r: Recorder) {
    let d = NSDictionary(objects: [str("12")], forKeys: [str(FileAttributeKey.size.rawValue)])
    r.record("answer", d.fileSize())
}
