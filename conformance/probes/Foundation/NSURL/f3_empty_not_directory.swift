// SPDX-License-Identifier: Apache-2.0
// F3: the empty path with isDirectory false. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f3_empty_not_directory(_ r: Recorder) {
    func relativeReadings(_ n: NSURL, _ p: String) {
        // A text in absolute form would hold the working directory or a home directory: only its form is recorded.
        func absoluteForm(_ t: String) -> Bool { t.hasPrefix("/") || t.lowercased().hasPrefix("file:") }
        let rs = n.relativeString
        let rp: String? = n.relativePath
        r.record(p + "relativeString_absoluteForm", absoluteForm(rs))
        r.record(p + "relativeString", absoluteForm(rs) ? nil : rs)
        r.record(p + "relativePath_absoluteForm", rp.map { absoluteForm($0) })
        r.record(p + "relativePath", (rp.map { absoluteForm($0) } ?? false) ? nil : rp)
        r.record(p + "baseURL_isNil", n.baseURL == nil)
    }
    let n = NSURL(fileURLWithPath: "", isDirectory: false)
    relativeReadings(n, "")
}
