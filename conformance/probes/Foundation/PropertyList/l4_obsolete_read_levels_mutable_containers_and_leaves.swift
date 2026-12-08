// SPDX-License-Identifier: Apache-2.0
// L4: propertyListFromData on the xml dictionary of M1 with mutable containers and leaves: the mutability of each level.
import Foundation
import ProbeKit

/// Reads with the obsolete method; records nil-ness, the shape, the format pointee and the description.
private func noteOld(_ r: Recorder, _ d: Data, _ o: PropertyListSerialization.MutabilityOptions?, preset: PropertyListSerialization.PropertyListFormat) -> Any? {
    var f = preset
    var desc: NSString? = nil
    let v: Any?
    if let o {
        v = PropertyListSerialization.propertyListFromData(d, mutabilityOption: o, format: &f, errorDescription: &desc)
    } else {
        v = PropertyListSerialization.propertyListFromData(d, format: &f, errorDescription: &desc)
    }
    r.record("is_nil", v == nil)
    r.record("value", v.map(shape))
    r.record("format", fname(f))
    r.record("description", desc.map { scrub($0 as String) })
    return v
}

/// Lower-case hexadecimal digits of the bytes.
private func hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d {
        s.append(digits[Int(b >> 4)])
        s.append(digits[Int(b & 15)])
    }
    return s
}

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

/// The name of a format.
private func fname(_ f: PropertyListSerialization.PropertyListFormat) -> String {
    if f == .openStep { return "openStep" }
    if f == .xml { return "xml" }
    if f == .binary { return "binary" }
    return "raw \(f.rawValue)"
}

/// The name of the XML element the writer gives the value, read from the XML output of a one-element array holding it ("integer", "real", "true", ...), or "throws".
private func kind(_ v: Any) -> String {
    guard let d = try? PropertyListSerialization.data(fromPropertyList: [v], format: .xml, options: 0),
          let s = String(data: d, encoding: .utf8),
          let a = s.range(of: "<array>") else { return "throws" }
    let rest = s[a.upperBound...]
    guard let lt = rest.firstIndex(of: "<") else { return "none" }
    var name = ""
    for c in rest[rest.index(after: lt)...] {
        if c == ">" || c == "/" || c == " " { break }
        name.append(c)
    }
    return name
}

/// A recordable picture of a value read: its kind and content, nested for arrays and dictionaries; a number carries the XML element it is written as.
private func shape(_ v: Any) -> Any {
    if let s = v as? String { return ["string": s] }
    if let d = v as? Data { return ["data": hex(d)] }
    if let t = v as? Date { return ["date": t.timeIntervalSinceReferenceDate] }
    if let a = v as? [Any] { return ["array": a.map(shape)] }
    if let m = v as? [String: Any] {
        var o: [String: Any] = [:]
        for (k, x) in m { o[k] = shape(x) }
        return ["dict": o]
    }
    if let n = v as? NSNumber { return ["number": kind(n), "int64": n.int64Value, "double": n.doubleValue] }
    return ["other": true]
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

func probe_Foundation_PropertyList_l4_obsolete_read_levels_mutable_containers_and_leaves(_ r: Recorder) {
    let v = noteOld(r, utf8("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist version=\"1.0\">\n<dict>\n\t<key>a</key>\n\t<array>\n\t\t<string>x</string>\n\t</array>\n\t<key>d</key>\n\t<dict>\n\t\t<key>k</key>\n\t\t<string>v</string>\n\t</dict>\n\t<key>s</key>\n\t<string>str</string>\n\t<key>x</key>\n\t<data>\n\tAQI=\n\t</data>\n</dict>\n</plist>\n"), .mutableContainersAndLeaves, preset: .openStep)
    guard let v else { return }
    noteLevels(r, v)
}
