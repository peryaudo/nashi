// SPDX-License-Identifier: Apache-2.0
// O10: a dictionary of an array, a dictionary, a string and data read from openstep with mutable containers and leaves: the mutability of each level.
import Foundation
import ProbeKit

/// The UTF-8 bytes of a string.
private func utf8(_ s: String) -> Data { Data(s.utf8) }

/// Whether an object is of the class given.
private func isKind(_ x: Any?, _ c: AnyClass) -> Bool { (x as? NSObject)?.isKind(of: c) ?? false }

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass?, _ d: AnyClass) -> Bool {
    guard let c else { return false }
    return ObjectIdentifier(c) == ObjectIdentifier(d)
}

/// Archives an object with secure coding and unarchives it allowing the immutable and the mutable class of an array, a dictionary, a string and data: the result, or nil when either step threw.
private func archiveBack(_ object: Any) -> Any? {
    let classes: [AnyClass] = [NSArray.self, NSMutableArray.self, NSDictionary.self, NSMutableDictionary.self, NSString.self, NSMutableString.self, NSData.self, NSMutableData.self]
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data)
}

/// Records the mutability readings of a dictionary holding an array under "a", a dictionary under "d", a string under "s" and data under "x": each container's class after an archive round trip (archiving keeps mutability), and the class the keyed archiver is told to write for the string and the data.
private func noteLevels(_ r: Recorder, _ v: Any) {
    let back = archiveBack(v)
    r.record("archive_ok", back != nil)
    let b = back as? NSDictionary
    r.record("root_mutable", isKind(back, NSMutableDictionary.self))
    r.record("array_mutable", isKind(b?.object(forKey: "a"), NSMutableArray.self))
    r.record("dictionary_mutable", isKind(b?.object(forKey: "d"), NSMutableDictionary.self))
    r.record("data_mutable", isKind(b?.object(forKey: "x"), NSMutableData.self))
    let m = v as? NSDictionary
    let s = m?.object(forKey: "s") as? NSObject
    let x = m?.object(forKey: "x") as? NSObject
    r.record("string_archiver_class_is_mutable", same(s?.classForKeyedArchiver, NSMutableString.self))
    r.record("string_archiver_class_is_immutable", same(s?.classForKeyedArchiver, NSString.self))
    r.record("data_archiver_class_is_mutable", same(x?.classForKeyedArchiver, NSMutableData.self))
    r.record("data_archiver_class_is_immutable", same(x?.classForKeyedArchiver, NSData.self))
}

func probe_Foundation_PropertyList_o10_levels_openstep_mutable_containers_and_leaves(_ r: Recorder) {
    let v = try? PropertyListSerialization.propertyList(from: utf8("{a = (x); d = {k = v;}; s = str; x = <0102>;}"), options: .mutableContainersAndLeaves, format: nil)
    r.record("ok", v != nil)
    guard let v else { return }
    noteLevels(r, v)
}
