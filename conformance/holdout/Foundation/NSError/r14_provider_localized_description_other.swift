// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r14_provider_localized_description_other_Log: @unchecked Sendable {
    var keys: [String] = []
}

func probe_Foundation_NSError_r14_provider_localized_description_other(_ r: Recorder) {
    let d = "probe.NSError.r14_provider_localized_description_other"
    let answered: String = NSLocalizedDescriptionKey
    let answer = "Q-OTHER-DESC"
    let log = PE_r14_provider_localized_description_other_Log()
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        log.keys.append(key)
        if key == answered { return answer }
        return nil
    }
    let e = NSError(domain: d, code: 14)
    let text = e.description
    r.record("contains_answer", text.contains(answer))
    r.record("keys_asked", log.keys)
    r.record("userInfo_keys", e.userInfo.keys.sorted())
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
