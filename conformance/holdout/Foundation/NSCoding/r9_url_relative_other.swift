// SPDX-License-Identifier: Apache-2.0
// R9: as the public probe r9_url_relative, with "../x?y=1" against https://example.org/p/q/.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r9_url_relative_other(_ r: Recorder) {
    let root = URL(string: "../x?y=1", relativeTo: URL(string: "https://example.org/p/q/")!)!

    var archived = false
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
        archived = true
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    r.record("archived", archived)
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSURL.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let url = result as? NSURL
    r.record("absolute", url?.absoluteString)
    r.record("relative", url?.relativeString)
    r.record("base_is_nil", url.map { $0.baseURL == nil })
}
