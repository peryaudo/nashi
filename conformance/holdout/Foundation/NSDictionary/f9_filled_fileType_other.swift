// SPDX-License-Identifier: Apache-2.0
// F9: fileType() with the type key alone holding the directory type.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_f9_filled_fileType_other(_ r: Recorder) {
    let d = NSDictionary(objects: [str(FileAttributeType.typeDirectory.rawValue)], forKeys: [str(FileAttributeKey.type.rawValue)])
    r.record("answer", d.fileType())
}
