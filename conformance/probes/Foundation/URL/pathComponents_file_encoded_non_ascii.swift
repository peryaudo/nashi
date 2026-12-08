// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_pathComponents_file_encoded_non_ascii(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/caf%C3%A9") else {
        r.record("parsed", false)
        return
    }
    r.record("scalars", u.pathComponents.map { $0.unicodeScalars.map { Int($0.value) } })
}
