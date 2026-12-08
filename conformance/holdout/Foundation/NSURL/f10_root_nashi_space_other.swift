// SPDX-License-Identifier: Apache-2.0
// F10: fileURL(withPathComponents:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f10_root_nashi_space_other(_ r: Recorder) {
    let u = NSURL.fileURL(withPathComponents: ["/", "probe", "x y"])
    r.record("isNil", u == nil)
    if let u {
        let n = u as NSURL
        r.record("relativeString", n.relativeString)
        r.record("path", n.path)
        r.record("pathComponents", n.pathComponents)
        r.record("hasDirectoryPath", n.hasDirectoryPath)
    }
}
