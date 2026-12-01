// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_k4_key_in_literal(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.k4_key_in_literal", code: 1, userInfo: [NSLocalizedDescriptionKey: "x"])
    r.record("userInfo_count", e.userInfo.count)
    r.record("localizedDescription", e.localizedDescription)
}
