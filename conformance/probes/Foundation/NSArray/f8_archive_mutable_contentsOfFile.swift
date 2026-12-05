// SPDX-License-Identifier: Apache-2.0
// F8: an array read with NSMutableArray(contentsOfFile:), archived and unarchived allowing both classes of each kind: whether each level comes back as the mutable class (archiving keeps mutability, D41; R1 and R2 show the reading separates).
import Foundation
import ProbeKit

/// Archives an object with secure coding and unarchives it allowing the immutable and the mutable class of an array, a dictionary and a string: the result, or nil and whether either step threw.
private func roundTrip(_ object: Any) -> (Any?, Bool) {
    let classes: [AnyClass] = [NSArray.self, NSMutableArray.self, NSDictionary.self, NSMutableDictionary.self, NSString.self, NSMutableString.self]
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data)
        return (back, false)
    } catch {
        return (nil, true)
    }
}

/// The element at an index of an array, or nil when there is no array or the index is not below its count.
private func element(_ a: NSArray?, _ i: Int) -> Any? {
    guard let a, i < a.count else { return nil }
    return a.object(at: i)
}

/// Whether an object is of the class given.
private func isKind(_ x: Any?, _ c: AnyClass) -> Bool { (x as? NSObject)?.isKind(of: c) ?? false }

/// Records whether the unarchived array and each of its three elements (a nested array, a dictionary, a string) are of the mutable class.
private func recordLevels(_ r: Recorder, _ back: Any?) {
    let b = back as? NSArray
    r.record("count", b?.count)
    r.record("array_mutable", isKind(back, NSMutableArray.self))
    r.record("nested_mutable", isKind(element(b, 0), NSMutableArray.self))
    r.record("dictionary_mutable", isKind(element(b, 1), NSMutableDictionary.self))
    r.record("string_mutable", isKind(element(b, 2), NSMutableString.self))
}

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f8_archive_mutable_contentsOfFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f8_archive_mutable_contentsOfFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let src = NSArray(array: [NSArray(array: ["x"]), NSDictionary(object: "v", forKey: NSString(string: "k")), "s \u{E9}l\u{E9}ment read back from the file"])
    _ = src.write(to: url, atomically: true)
    let a: NSArray? = NSMutableArray(contentsOfFile: url.path)
    r.record("is_nil", a == nil)
    guard let a else { return }
    let (back, threw) = roundTrip(a)
    r.record("threw", threw)
    recordLevels(r, back)
}
