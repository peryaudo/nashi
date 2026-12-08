// SPDX-License-Identifier: Apache-2.0
// M3: the keys of a dictionary read from xml with mutableContainersAndLeaves: the class the keyed archiver is told to write for each key.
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

func probe_Foundation_PropertyList_m3_keys_xml(_ r: Recorder) {
    let v = try? PropertyListSerialization.propertyList(from: utf8("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist version=\"1.0\">\n<dict>\n\t<key>a</key>\n\t<array>\n\t\t<string>x</string>\n\t</array>\n\t<key>d</key>\n\t<dict>\n\t\t<key>k</key>\n\t\t<string>v</string>\n\t</dict>\n\t<key>s</key>\n\t<string>str</string>\n\t<key>x</key>\n\t<data>\n\tAQI=\n\t</data>\n</dict>\n</plist>\n"), options: .mutableContainersAndLeaves, format: nil)
    let m = v as? NSDictionary
    r.record("ok", m != nil)
    guard let m else { return }
    var mutable: [Bool] = []
    var immutable: [Bool] = []
    for k in m.allKeys.compactMap({ $0 as? NSString }).sorted(by: { ($0 as String) < ($1 as String) }) {
        mutable.append(same(k.classForKeyedArchiver, NSMutableString.self))
        immutable.append(same(k.classForKeyedArchiver, NSString.self))
    }
    r.record("key_archiver_class_is_mutable", mutable)
    r.record("key_archiver_class_is_immutable", immutable)
}
