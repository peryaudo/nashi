// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_isDirectory_false_trailing_slash(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/nashi/dir/", isDirectory: false)
    r.record("absoluteString", u.absoluteString)
}
