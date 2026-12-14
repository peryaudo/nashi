// SPDX-License-Identifier: Apache-2.0
// F12: fileOwnerAccountID() of a mutable dictionary after its one key is replaced, then removed.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_f12_fileOwnerAccountID_other(_ r: Recorder) {
    let m = NSMutableDictionary()
    let key = str(FileAttributeKey.ownerAccountID.rawValue)
    m.setObject(num(77), forKey: key)
    m.setObject(num(78), forKey: key)
    r.record("replaced", m.fileOwnerAccountID()?.intValue)
    m.removeObject(forKey: key)
    r.record("removed", m.fileOwnerAccountID()?.intValue)
}
