// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_isFileURL_scheme_starts_with_file(_ r: Recorder) {
    guard let u = URL(string: "filesystem:/a") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.isFileURL)
}
