// SPDX-License-Identifier: Apache-2.0
// F12: fileModificationDate() of a mutable dictionary after its one key is replaced, then removed.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_f12_fileModificationDate_other(_ r: Recorder) {
    let m = NSMutableDictionary()
    let key = str(FileAttributeKey.modificationDate.rawValue)
    m.setObject(NSDate(timeIntervalSinceReferenceDate: 55), forKey: key)
    m.setObject(NSDate(timeIntervalSinceReferenceDate: 66), forKey: key)
    r.record("replaced", m.fileModificationDate()?.timeIntervalSinceReferenceDate)
    m.removeObject(forKey: key)
    r.record("removed", m.fileModificationDate()?.timeIntervalSinceReferenceDate)
}
