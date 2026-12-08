// SPDX-License-Identifier: Apache-2.0
// E4: the underlying error of a failed read from an unopened file stream: its domain and code, if the user info holds one.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_e4_stream_underlying_error(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("Foundation_PropertyList_e4_stream_underlying_error.plist")
    try? FileManager.default.removeItem(at: url)
    guard let s = InputStream(fileAtPath: url.path) else {
        r.record("stream_made", false)
        return
    }
    r.record("stream_made", true)
    s.open()
    do {
        _ = try PropertyListSerialization.propertyList(with: s, options: [], format: nil)
        r.record("threw", false)
    } catch {
        r.record("threw", true)
        let u = (error as NSError).userInfo[NSUnderlyingErrorKey] as? NSError
        r.record("has_underlying", u != nil)
        r.record("underlying_domain", u?.domain)
        r.record("underlying_code", u?.code)
    }
    s.close()
}
