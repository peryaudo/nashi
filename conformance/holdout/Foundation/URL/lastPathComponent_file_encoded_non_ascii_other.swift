// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_file_encoded_non_ascii_other(_ r: Recorder) {
    guard let u = URL(string: "file:///probe/x/r%C3%A9sum%C3%A9") else {
        r.record("parsed", false)
        return
    }
    r.record("scalars", u.lastPathComponent.unicodeScalars.map { Int($0.value) })
}
