// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c2_payload_codes_E: CustomNSError {
    case a, b(Int), c, d(String), e
}

func probe_Foundation_NSError_c2_payload_codes(_ r: Recorder) {
    let values: [PE_c2_payload_codes_E] = [.a, .b(1), .b(2), .c, .d("x"), .e]
    r.record("codes", values.map { $0.errorCode })
    r.record("bridged_codes", values.map { ($0 as NSError).code })
}
