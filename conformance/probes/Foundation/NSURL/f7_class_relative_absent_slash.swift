// SPDX-License-Identifier: Apache-2.0
// F7: fileURL(withPath:relativeTo: nil).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f7_class_relative_absent_slash(_ r: Recorder) {
    let u = NSURL.fileURL(withPath: "/nashi-probe-absent/x/", relativeTo: nil)
    r.record("absoluteString", u.absoluteString)
    r.record("hasDirectoryPath", u.hasDirectoryPath)
}
