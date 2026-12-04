// SPDX-License-Identifier: Apache-2.0
// F10: fileSize() where the size key holds NSNumber(value: -5): the answer.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_f10_size_negative_other(_ r: Recorder) {
    let d = NSDictionary(objects: [NSNumber(value: -5)], forKeys: [str(FileAttributeKey.size.rawValue)])
    r.record("answer", d.fileSize())
}
