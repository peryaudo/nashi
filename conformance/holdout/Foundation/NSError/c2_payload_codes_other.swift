// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c2_payload_codes_other_E: CustomNSError {
    case p(Int), q, r(String, Int), s
}

func probe_Foundation_NSError_c2_payload_codes_other(_ r: Recorder) {
    let values: [PE_c2_payload_codes_other_E] = [.p(0), .q, .r("y", 3), .s, .p(-9)]
    r.record("codes", values.map { $0.errorCode })
    r.record("bridged_codes", values.map { ($0 as NSError).code })
}
