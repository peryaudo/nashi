// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_dataRepresentation_relative_to_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "?q=1", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("text", String(decoding: u.dataRepresentation, as: UTF8.self))
}
