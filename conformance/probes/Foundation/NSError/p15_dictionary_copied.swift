// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p15_dictionary_copied(_ r: Recorder) {
    var info: [String: Any] = ["s": "v", "n": 1]
    let e = NSError(domain: "probe.NSError.p15_dictionary_copied", code: 15, userInfo: info)
    info["added"] = 2
    r.record("variable_keys", info.keys.sorted())
    r.record("error_keys", e.userInfo.keys.sorted())
}
