// SPDX-License-Identifier: Apache-2.0
// F9: fileSize() with the size key alone holding 99.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_f9_filled_fileSize_other(_ r: Recorder) {
    let d = NSDictionary(objects: [num(99)], forKeys: [str(FileAttributeKey.size.rawValue)])
    r.record("answer", d.fileSize())
}
