// SPDX-License-Identifier: Apache-2.0
// F9: fileModificationDate() of a file-attribute dictionary made by hand with every key filled.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// A file-attribute dictionary made by hand: every key of the sixteen accessors, keyed by the
/// raw value of its FileAttributeKey.
private func filledAttributes() -> NSDictionary {
    let pairs: [(FileAttributeKey, Any)] = [
        (FileAttributeKey.size, num(1234)),
        (FileAttributeKey.type, str(FileAttributeType.typeRegular.rawValue)),
        (FileAttributeKey.creationDate, NSDate(timeIntervalSinceReferenceDate: 1000)),
        (FileAttributeKey.modificationDate, NSDate(timeIntervalSinceReferenceDate: 2000)),
        (FileAttributeKey.posixPermissions, num(1234)),
        (FileAttributeKey.ownerAccountID, num(1234)),
        (FileAttributeKey.ownerAccountName, str("owner")),
        (FileAttributeKey.groupOwnerAccountID, num(1234)),
        (FileAttributeKey.groupOwnerAccountName, str("group")),
        (FileAttributeKey.extensionHidden, NSNumber(value: true)),
        (FileAttributeKey.immutable, NSNumber(value: true)),
        (FileAttributeKey.appendOnly, NSNumber(value: true)),
        (FileAttributeKey.systemFileNumber, num(1234)),
        (FileAttributeKey.systemNumber, num(1234)),
        (FileAttributeKey.hfsTypeCode, num(0x41424344)),
        (FileAttributeKey.hfsCreatorCode, num(0x41424344))
    ]
    return NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0.rawValue) as any NSCopying })
}

func probe_Foundation_NSDictionary_f9_filled_fileModificationDate(_ r: Recorder) {
    let d = filledAttributes()
    r.record("answer", d.fileModificationDate()?.timeIntervalSinceReferenceDate)
}
