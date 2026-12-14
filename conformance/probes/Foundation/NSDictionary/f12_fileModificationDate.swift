// SPDX-License-Identifier: Apache-2.0
// F12: fileModificationDate() of a mutable copy of the F9 dictionary after its key is replaced, then removed.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// A file-attribute dictionary made by hand: every key of the sixteen accessors, keyed by the
/// raw value of its FileAttributeKey, each integer key with a value of its own. The three Bool keys
/// all hold true, or, when onlyTrue names one of them, that one holds true and the other two false.
private func filledAttributes(onlyTrue: FileAttributeKey? = nil) -> NSDictionary {
    func flag(_ k: FileAttributeKey) -> NSNumber { NSNumber(value: onlyTrue == nil || onlyTrue == k) }
    let pairs: [(FileAttributeKey, Any)] = [
        (FileAttributeKey.size, num(1201)),
        (FileAttributeKey.type, str(FileAttributeType.typeRegular.rawValue)),
        (FileAttributeKey.creationDate, NSDate(timeIntervalSinceReferenceDate: 1000)),
        (FileAttributeKey.modificationDate, NSDate(timeIntervalSinceReferenceDate: 2000)),
        (FileAttributeKey.posixPermissions, num(420)),
        (FileAttributeKey.ownerAccountID, num(501)),
        (FileAttributeKey.ownerAccountName, str("owner")),
        (FileAttributeKey.groupOwnerAccountID, num(20)),
        (FileAttributeKey.groupOwnerAccountName, str("group")),
        (FileAttributeKey.extensionHidden, flag(.extensionHidden)),
        (FileAttributeKey.immutable, flag(.immutable)),
        (FileAttributeKey.appendOnly, flag(.appendOnly)),
        (FileAttributeKey.systemFileNumber, num(7777)),
        (FileAttributeKey.systemNumber, num(3333)),
        (FileAttributeKey.hfsTypeCode, num(0x41424344)),
        (FileAttributeKey.hfsCreatorCode, num(0x45464748))
    ]
    return NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0.rawValue) as any NSCopying })
}

func probe_Foundation_NSDictionary_f12_fileModificationDate(_ r: Recorder) {
    let m = filledAttributes().mutableCopy() as! NSMutableDictionary
    let key = str(FileAttributeKey.modificationDate.rawValue)
    m.setObject(NSDate(timeIntervalSinceReferenceDate: 4000), forKey: key)
    r.record("replaced", m.fileModificationDate()?.timeIntervalSinceReferenceDate)
    m.removeObject(forKey: key)
    r.record("removed", m.fileModificationDate()?.timeIntervalSinceReferenceDate)
}
