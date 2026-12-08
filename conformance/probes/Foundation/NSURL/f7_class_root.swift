// SPDX-License-Identifier: Apache-2.0
// F7: fileURL(withPath:), which may look at the file system.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f7_class_root(_ r: Recorder) {
    let u = NSURL.fileURL(withPath: "/")
    r.record("absoluteString", u.absoluteString)
    r.record("hasDirectoryPath", u.hasDirectoryPath)
}
