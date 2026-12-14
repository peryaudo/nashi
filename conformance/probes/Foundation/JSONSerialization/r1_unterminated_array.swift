// SPDX-License-Identifier: Apache-2.0
// R1: the error of reading an array that ends after a comma, empty options.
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

func probe_Foundation_JSONSerialization_r1_unterminated_array(_ r: Recorder) {
    read(r, "[null,")
}
