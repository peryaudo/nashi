// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_pathExtension_invalid_utf8_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x%FEy.md") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.pathExtension)
}
