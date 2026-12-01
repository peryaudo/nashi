// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c6_enum_int_raw_E: Int, Error {
    case a = 10, b = 20
}

func probe_Foundation_NSError_c6_enum_int_raw(_ r: Recorder) {
    r.record("codes", [PE_c6_enum_int_raw_E.a, .b].map { ($0 as NSError).code })
}
