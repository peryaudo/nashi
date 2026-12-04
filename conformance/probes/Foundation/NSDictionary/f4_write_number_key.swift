// SPDX-License-Identifier: Apache-2.0
// F4: write(to:) of a dictionary with an NSNumber key: threw and the error.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSDictionary_f4_write_number_key(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f4_write_number_key.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let d = NSDictionary(objects: [str("v")], forKeys: [num(1)])
    do {
        try d.write(to: url)
        r.record("threw", false)
    } catch {
        r.record("threw", true)
        r.record("error", errorInfo(error))
    }
}
