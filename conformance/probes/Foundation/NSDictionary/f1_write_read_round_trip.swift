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

/// A dictionary of every kind of property-list object, made with init(objects:forKeys:).
private func propertyListDictionary() -> NSDictionary {
    let inner = NSDictionary(objects: [NSString(string: "v")], forKeys: [NSString(string: "k")])
    let objects: [Any] = [
        NSString(string: "text"), NSNumber(value: 7), NSNumber(value: 1.5), NSNumber(value: true),
        NSData(data: Data([1, 2])), NSDate(timeIntervalSinceReferenceDate: 0),
        NSArray(array: [NSNumber(value: 1), NSNumber(value: 2)]), inner,
    ]
    let keys = ["string", "int", "double", "bool", "data", "date", "array", "dict"]
    return NSDictionary(objects: objects, forKeys: keys.map { NSString(string: $0) as any NSCopying })
}

func probe_Foundation_NSDictionary_f1_write_read_round_trip(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f1_write_read_round_trip.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let d = propertyListDictionary()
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
