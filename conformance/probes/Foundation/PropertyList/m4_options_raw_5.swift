// SPDX-License-Identifier: Apache-2.0
// M4: reading the xml dictionary with MutabilityOptions(rawValue: 5): success and the mutability of each level, or the error (may end the process).
import Foundation
import ProbeKit

/// The UTF-8 bytes of a string.
private func utf8(_ s: String) -> Data { Data(s.utf8) }

/// The text with every run of hexadecimal digits after "0x" replaced by "?", so that no address is recorded.
private func scrub(_ s: String) -> String {
    var out = ""
    let chars = Array(s)
    var i = 0
    while i < chars.count {
        if chars[i] == "0", i + 1 < chars.count, chars[i + 1] == "x", i + 2 < chars.count, chars[i + 2].isHexDigit {
            out += "0x?"
            i += 2
            while i < chars.count, chars[i].isHexDigit { i += 1 }
            continue
        }
        out.append(chars[i])
        i += 1
    }
    return out
}

/// Records an error: its domain and code, which of the five property-list codes it is, the sorted keys of its user info, the debug description (addresses scrubbed) and the localized description.
private func noteError(_ r: Recorder, _ p: String, _ error: Error) {
    let e = error as NSError
    r.record(p + "domain", e.domain)
    r.record(p + "code", e.code)
    r.record(p + "is_read_corrupt", e.code == NSPropertyListReadCorruptError)
    r.record(p + "is_read_unknown_version", e.code == NSPropertyListReadUnknownVersionError)
    r.record(p + "is_read_stream", e.code == NSPropertyListReadStreamError)
    r.record(p + "is_write_stream", e.code == NSPropertyListWriteStreamError)
    r.record(p + "is_write_invalid", e.code == NSPropertyListWriteInvalidError)
    r.record(p + "userinfo_keys", e.userInfo.keys.sorted())
    r.record(p + "debug_description", (e.userInfo[NSDebugDescriptionErrorKey] as? String).map(scrub))
    r.record(p + "localized_description", scrub(e.localizedDescription))
}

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

func probe_Foundation_PropertyList_m4_options_raw_5(_ r: Recorder) {
    do {
        let v = try PropertyListSerialization.propertyList(from: utf8("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist version=\"1.0\">\n<dict>\n\t<key>a</key>\n\t<array>\n\t\t<string>x</string>\n\t</array>\n\t<key>d</key>\n\t<dict>\n\t\t<key>k</key>\n\t\t<string>v</string>\n\t</dict>\n\t<key>s</key>\n\t<string>str</string>\n\t<key>x</key>\n\t<data>\n\tAQI=\n\t</data>\n</dict>\n</plist>\n"), options: PropertyListSerialization.MutabilityOptions(rawValue: 5), format: nil)
        r.record("threw", false)
        noteLevels(r, v)
    } catch {
        r.record("threw", true)
        noteError(r, "error_", error)
    }
}
