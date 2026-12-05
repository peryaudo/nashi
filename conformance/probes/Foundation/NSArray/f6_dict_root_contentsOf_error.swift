// SPDX-License-Identifier: Apache-2.0
// F6: NSArray(contentsOf:error:) on a file that is a property list whose root is a dictionary: whether it threw, domain and code.
import Foundation
import ProbeKit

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

func probe_Foundation_NSArray_f6_dict_root_contentsOf_error(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f6_dict_root_contentsOf_error.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    _ = NSDictionary(object: "v", forKey: NSString(string: "k")).write(to: url, atomically: true)
    var error: [String: Any]?
    do { _ = try NSArray(contentsOf: url, error: ()) } catch let e { error = errorCode(e) }
    r.record("threw", error != nil)
    r.record("error", error)
}
