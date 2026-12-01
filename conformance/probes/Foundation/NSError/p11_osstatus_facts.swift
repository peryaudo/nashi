// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_osstatus_facts(_ r: Recorder) {
    let codes: [Int] = [-50, 987654321]
    let errors = codes.map { NSError(domain: NSOSStatusErrorDomain, code: $0) }
    r.record("userInfo_count_before", errors.map { $0.userInfo.count })
    r.record("contains_domain", errors.map { $0.localizedDescription.contains(NSOSStatusErrorDomain) })
    r.record("contains_code", zip(codes, errors).map { $1.localizedDescription.contains(String($0)) })
    r.record("failureReason_is_nil", errors.map { $0.localizedFailureReason == nil })
    r.record("suggestion_is_nil", errors.map { $0.localizedRecoverySuggestion == nil })
    r.record("userInfo_count_after", errors.map { $0.userInfo.count })
}
