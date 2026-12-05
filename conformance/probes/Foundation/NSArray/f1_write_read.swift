// SPDX-License-Identifier: Apache-2.0
// F1: write(to:) of a property-list array, then NSArray(contentsOf:error:): threw, count, each element converted, first bytes.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

/// At most the first eight bytes of a file, decoded as UTF-8 with replacement, or nil when it cannot be read.
private func firstBytes(_ url: URL) -> String? {
    guard let data = try? Data(contentsOf: url) else { return nil }
    return String(decoding: data.prefix(8), as: UTF8.self)
}

/// An array of property-list objects: a string, the integer 7, the double 2.5, true, an array of two strings, a dictionary of one entry.
private func plistArray() -> NSArray {
    NSArray(array: ["s", 7, 2.5, true, NSArray(array: ["x", "y"]), NSDictionary(object: "v", forKey: NSString(string: "k"))] as [Any])
}

func probe_Foundation_NSArray_f1_write_read(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f1_write_read.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    var wrote = true
    do { try plistArray().write(to: url) } catch { wrote = false }
    r.record("write_threw", !wrote)
    var back: NSArray?
    do { back = try NSArray(contentsOf: url, error: ()) } catch { back = nil }
    r.record("read_threw", back == nil)
    r.record("count", back?.count)
    r.record("string", text(back?.object(at: 0)))
    r.record("int", int(back?.object(at: 1)))
    r.record("double", (back?.object(at: 2) as? NSNumber)?.doubleValue)
    r.record("bool_as_bool", back?.object(at: 3) as? Bool)
    r.record("nested", (back?.object(at: 4) as? NSArray).map { texts($0) })
    r.record("dict_v", ((back?.object(at: 5) as? NSDictionary)?.object(forKey: "k")) as? String)
    r.record("first_bytes", firstBytes(url))
}
