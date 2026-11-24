// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_isFileURL_uppercase_scheme(_ r: Recorder) {
    guard let u = URL(string: "FILE:///nashi/a") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.isFileURL)
}
