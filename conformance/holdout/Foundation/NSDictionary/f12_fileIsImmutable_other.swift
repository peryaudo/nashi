// SPDX-License-Identifier: Apache-2.0
// F12: fileIsImmutable() of a mutable dictionary after its one key is replaced, then removed.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_f12_fileIsImmutable_other(_ r: Recorder) {
    let m = NSMutableDictionary()
    let key = str(FileAttributeKey.immutable.rawValue)
    m.setObject(NSNumber(value: false), forKey: key)
    m.setObject(NSNumber(value: true), forKey: key)
    r.record("replaced", m.fileIsImmutable())
    m.removeObject(forKey: key)
    r.record("removed", m.fileIsImmutable())
}
