// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r14_provider_nsdescription_Log: @unchecked Sendable {
    var keys: [String] = []
}

func probe_Foundation_NSError_r14_provider_nsdescription(_ r: Recorder) {
    let d = "probe.NSError.r14_provider_nsdescription"
    let answered: String = "NSDescription"
    let answer = "P-DESC4"
    let log = PE_r14_provider_nsdescription_Log()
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
