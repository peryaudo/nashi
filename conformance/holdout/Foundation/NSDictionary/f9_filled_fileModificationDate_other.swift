// SPDX-License-Identifier: Apache-2.0
// F9: fileModificationDate() with the key alone holding a date.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_f9_filled_fileModificationDate_other(_ r: Recorder) {
    let d = NSDictionary(objects: [NSDate(timeIntervalSinceReferenceDate: 100.5)], forKeys: [str(FileAttributeKey.modificationDate.rawValue)])
    r.record("answer", d.fileModificationDate()?.timeIntervalSinceReferenceDate)
}
