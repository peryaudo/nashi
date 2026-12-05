// SPDX-License-Identifier: Apache-2.0
// F8 (string level): control, an array of the shape F8 writes made in memory of mutable classes at every level: the class the keyed archiver and the coder are told to write for the string element, and whether unarchiving that string alone allowing only NSString throws (the archive reading of isKind(of:) does not separate strings: f8_archive_control_immutable).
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

func probe_Foundation_NSArray_f8_string_class_control_mutable(_ r: Recorder) {
    let a: NSArray = NSMutableArray(array: [NSMutableArray(array: ["x"]), NSMutableDictionary(object: "v", forKey: NSString(string: "k")), NSMutableString(string: "s \u{E9}l\u{E9}ment read back from the file")])
    recordString(r, a)
}
