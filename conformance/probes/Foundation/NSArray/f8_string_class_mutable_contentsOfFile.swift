// SPDX-License-Identifier: Apache-2.0
// F8 (string level): an array written, then read with NSMutableArray(contentsOfFile:): the class the keyed archiver and the coder are told to write for the string element, and whether unarchiving that string alone allowing only NSString throws (the archive reading of isKind(of:) does not separate strings: f8_archive_control_immutable).
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass?, _ d: AnyClass) -> Bool {
    guard let c else { return false }
    return ObjectIdentifier(c) == ObjectIdentifier(d)
}

/// Archives a string with secure coding and unarchives it allowing NSString only: whether either step threw.
private func strictRoundTripThrows(_ s: NSObject) -> Bool {
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: s, requiringSecureCoding: true)
        _ = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSString.self], from: data)
        return false
    } catch {
        return true
    }
}

/// Records the readings of the element at index 2 of an array, the string.
private func recordString(_ r: Recorder, _ a: NSArray) {
    r.record("count", a.count)
    guard a.count > 2, let s = a.object(at: 2) as? NSObject else {
        r.record("is_object", false)
        return
    }
    r.record("is_object", true)
    r.record("archiver_class_is_nsmutablestring", same(s.classForKeyedArchiver, NSMutableString.self))
    r.record("archiver_class_is_nsstring", same(s.classForKeyedArchiver, NSString.self))
    r.record("coder_class_is_nsmutablestring", same(s.classForCoder, NSMutableString.self))
    r.record("coder_class_is_nsstring", same(s.classForCoder, NSString.self))
    r.record("strict_unarchive_threw", strictRoundTripThrows(s))
}

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f8_string_class_mutable_contentsOfFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f8_string_class_mutable_contentsOfFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let src = NSArray(array: [NSArray(array: ["x"]), NSDictionary(object: "v", forKey: NSString(string: "k")), "s \u{E9}l\u{E9}ment read back from the file"])
    _ = src.write(to: url, atomically: true)
    let a: NSArray? = NSMutableArray(contentsOfFile: url.path)
    r.record("is_nil", a == nil)
    guard let a else { return }
    recordString(r, a)
}
