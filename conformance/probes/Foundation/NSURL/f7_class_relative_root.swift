// SPDX-License-Identifier: Apache-2.0
// F7: fileURL(withPath:relativeTo: nil).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f7_class_relative_root(_ r: Recorder) {
    let u = NSURL.fileURL(withPath: "/", relativeTo: nil)
    r.record("absoluteString", u.absoluteString)
    r.record("hasDirectoryPath", u.hasDirectoryPath)
}
