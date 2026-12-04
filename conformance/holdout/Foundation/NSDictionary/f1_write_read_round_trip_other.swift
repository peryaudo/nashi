// SPDX-License-Identifier: Apache-2.0
// F1: write(to:) of a dictionary of property-list objects, then NSDictionary(contentsOf:error:): threw, equal, and the boolean read back.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSDictionary_f1_write_read_round_trip_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f1_write_read_round_trip_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let d = NSDictionary(objects: [NSString(string: "z"), NSNumber(value: false), NSArray(array: [NSString(string: "q")])], forKeys: [NSString(string: "s"), NSString(string: "bool"), NSString(string: "list")])
    var threw = false
    do { try d.write(to: url) } catch { threw = true }
    r.record("write_threw", threw)
    let back = try? NSDictionary(contentsOf: url, error: ())
    r.record("read", back != nil)
    r.record("equal", back?.isEqual(d) ?? false)
    let b = back?.object(forKey: "bool")
    r.record("bool_as_bool", b as? Bool)
    r.record("bool_int", int(b))
}
