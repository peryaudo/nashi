// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_isFileURL_file_other(_ r: Recorder) {
    guard let u = URL(string: "file:///probe/b/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.isFileURL)
}
