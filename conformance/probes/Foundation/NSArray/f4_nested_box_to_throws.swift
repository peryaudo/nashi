// SPDX-License-Identifier: Apache-2.0
// F4: write(to:) of an array holding Box(1) at the nested level: whether it threw, domain and code.
import Foundation
import ProbeKit

/// An object of the probe's own: equal to another Box with the same v, whatever its tag; it counts the isEqual(_:) calls it receives.
private final class Box: NSObject {
    let v: Int
    let tag: Int
    var eqCalls = 0
    init(_ v: Int, tag: Int = 0) {
        self.v = v
        self.tag = tag
    }
    override func isEqual(_ object: Any?) -> Bool {
        eqCalls += 1
        guard let other = object as? Box else { return false }
        return other.v == v
    }
    override var hash: Int { v }
}

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

/// The domain and code of an error, never its text.
private func errorCode(_ error: Error) -> [String: Any] {
    let e = error as NSError
    return ["domain": e.domain, "code": e.code]
}

func probe_Foundation_NSArray_f4_nested_box_to_throws(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f4_nested_box_to_throws.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let a = NSArray(array: ["a", NSArray(array: [Box(1)])])
    var error: [String: Any]?
    do { try a.write(to: url) } catch let e { error = errorCode(e) }
    r.record("threw", error != nil)
    r.record("error", error)
}
