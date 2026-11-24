// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_relativePath_encoded_space_decoded_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/base/") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "x%20y/z", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.relativePath)
}
