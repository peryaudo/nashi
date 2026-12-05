// SPDX-License-Identifier: Apache-2.0
// F4: write(toFile:atomically:) of an array holding Box(1) at the nested level: the Bool and whether a file exists.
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

func probe_Foundation_NSArray_f4_nested_box_toFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f4_nested_box_toFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let a = NSArray(array: ["a", NSArray(array: [Box(1)])])
    r.record("answered", a.write(toFile: url.path, atomically: true))
    r.record("exists", FileManager.default.fileExists(atPath: url.path))
}
