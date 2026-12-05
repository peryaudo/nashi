// SPDX-License-Identifier: Apache-2.0
// F1: write(to:) of an array holding a string, the integer -3, the double 0.125, false, an empty array and an empty dictionary, then NSArray(contentsOf:error:): threw, count, elements, first bytes.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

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

func probe_Foundation_NSArray_f1_write_read_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f1_write_read_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let a = NSArray(array: ["t", -3, 0.125, false, NSArray(), NSDictionary()] as [Any])
    var wrote = true
    do { try a.write(to: url) } catch { wrote = false }
    r.record("write_threw", !wrote)
    var back: NSArray?
    do { back = try NSArray(contentsOf: url, error: ()) } catch { back = nil }
    r.record("read_threw", back == nil)
    r.record("count", back?.count)
    r.record("string", text(back?.object(at: 0)))
    r.record("int", int(back?.object(at: 1)))
    r.record("double", (back?.object(at: 2) as? NSNumber)?.doubleValue)
    r.record("bool_as_bool", back?.object(at: 3) as? Bool)
    r.record("nested_count", (back?.object(at: 4) as? NSArray)?.count)
    r.record("dict_count", (back?.object(at: 5) as? NSDictionary)?.count)
    r.record("first_bytes", firstBytes(url))
}
