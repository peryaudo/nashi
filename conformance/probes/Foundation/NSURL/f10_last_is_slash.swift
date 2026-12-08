// SPDX-License-Identifier: Apache-2.0
// F10: fileURL(withPathComponents:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f10_last_is_slash(_ r: Recorder) {
    let u = NSURL.fileURL(withPathComponents: ["/", "a", "/"])
    r.record("isNil", u == nil)
    if let u {
        let n = u as NSURL
        r.record("relativeString", n.relativeString)
        r.record("path", n.path)
        r.record("pathComponents", n.pathComponents)
        r.record("hasDirectoryPath", n.hasDirectoryPath)
    }
}
