// SPDX-License-Identifier: Apache-2.0
// F1: fileURL(withPath:isDirectory:) bridged to NSURL, read through the class.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f1_class_bridged_space(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let n = NSURL.fileURL(withPath: "/nashi/a b", isDirectory: false) as NSURL
    r.record("absoluteString", absText(n))
    r.record("path", n.path)
    r.record("hasDirectoryPath", n.hasDirectoryPath)
    r.record("isFileURL", n.isFileURL)
    r.record("host", n.host)
    r.record("scheme", n.scheme)
}
