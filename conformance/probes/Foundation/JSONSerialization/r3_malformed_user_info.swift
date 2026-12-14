// SPDX-License-Identifier: Apache-2.0
// R3: the userInfo of the error for malformed input.
import Foundation
import ProbeKit

private func readInfo(_ r: Recorder, _ text: String) {
    do {
        _ = try JSONSerialization.jsonObject(with: Data(text.utf8), options: [])
        r.record("threw", false)
    } catch {
        let info = (error as NSError).userInfo
        r.record("threw", true)
        r.record("info", info.mapValues { String(describing: $0) })
    }
}

func probe_Foundation_JSONSerialization_r3_malformed_user_info(_ r: Recorder) {
    readInfo(r, "[null,")
}
