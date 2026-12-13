// SPDX-License-Identifier: Apache-2.0
// E1: what creating this pattern answers.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e1_unknown_character_name(_ r: Recorder) {
    do {
        _ = try NSRegularExpression(pattern: #"\N{NO SUCH NAME}"#)
        r.record("threw", false)
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
        r.record("keys", e.userInfo.keys.sorted())
        r.record("strings", e.userInfo.compactMapValues { $0 as? String })
        r.record("localized", e.localizedDescription)
    }
}
