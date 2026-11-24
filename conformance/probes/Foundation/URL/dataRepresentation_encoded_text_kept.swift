// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_dataRepresentation_encoded_text_kept(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a%20b") else {
        r.record("parsed", false)
        return
    }
    r.record("text", String(decoding: u.dataRepresentation, as: UTF8.self))
}
