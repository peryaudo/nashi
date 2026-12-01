// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p15_dictionary_copied_other(_ r: Recorder) {
    var info: [String: Any] = ["s": "v", "n": 1, "t": true]
    let e = NSError(domain: "probe.NSError.p15_dictionary_copied_other", code: -15, userInfo: info)
    info.removeValue(forKey: "s")
    r.record("variable_keys", info.keys.sorted())
    r.record("error_keys", e.userInfo.keys.sorted())
}
