// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_dataRepresentation_non_ascii_was_encoded(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/caf\u{E9}") else {
        r.record("parsed", false)
        return
    }
    r.record("text", String(decoding: u.dataRepresentation, as: UTF8.self))
}
