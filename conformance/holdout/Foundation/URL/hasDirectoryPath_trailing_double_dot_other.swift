// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hasDirectoryPath_trailing_double_dot_other(_ r: Recorder) {
    guard let u = URL(string: "file:///probe/x/..") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.hasDirectoryPath)
}
