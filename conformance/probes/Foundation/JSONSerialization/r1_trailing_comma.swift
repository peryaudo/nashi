// SPDX-License-Identifier: Apache-2.0
// R1: whether an array with a comma before its end is read, and the error if not.
import Foundation
import ProbeKit

private func read(_ r: Recorder, _ text: String) {
    do {
        let o = try JSONSerialization.jsonObject(with: Data(text.utf8), options: [])
        r.record("threw", false)
        r.record("is_array", o is NSArray)
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
    }
}

func probe_Foundation_JSONSerialization_r1_trailing_comma(_ r: Recorder) {
    read(r, "[1,]")
}
