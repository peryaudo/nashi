// SPDX-License-Identifier: Apache-2.0
// F10: components without a leading root: only the relative readings.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f10_relative(_ r: Recorder) {
    func urlRelativeReadings(_ u: URL, _ p: String) {
        // A text in absolute form would hold the working directory or a home directory: only its form is recorded.
        func absoluteForm(_ t: String) -> Bool { t.hasPrefix("/") || t.lowercased().hasPrefix("file:") }
        let rs = u.relativeString
        let rp = u.relativePath
        r.record(p + "relativeString_absoluteForm", absoluteForm(rs))
        r.record(p + "relativeString", absoluteForm(rs) ? nil : rs)
        r.record(p + "relativePath_absoluteForm", absoluteForm(rp))
        r.record(p + "relativePath", absoluteForm(rp) ? nil : rp)
        r.record(p + "baseURL_isNil", u.baseURL == nil)
    }
    let u = NSURL.fileURL(withPathComponents: ["nashi", "a"])
    r.record("isNil", u == nil)
    if let u {
        urlRelativeReadings(u, "")
    }
}
