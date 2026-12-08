// SPDX-License-Identifier: Apache-2.0
// F1: URL(fileURLWithPath:isDirectory:) of the same input, beside the class.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f1_url_space(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/nashi/a b", isDirectory: false)
    r.record("absoluteString", u.absoluteString)
    r.record("path", u.path)
    r.record("hasDirectoryPath", u.hasDirectoryPath)
    r.record("isFileURL", u.isFileURL)
    r.record("host", u.host)
    r.record("scheme", u.scheme)
}
