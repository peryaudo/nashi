// SPDX-License-Identifier: Apache-2.0
// R2: the error of reading a string at the top level, empty options.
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

func probe_Foundation_JSONSerialization_r2_scalar_string(_ r: Recorder) {
    read(r, "\"a\"")
}
