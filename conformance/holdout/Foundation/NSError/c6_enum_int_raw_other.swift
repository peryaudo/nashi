// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c6_enum_int_raw_other_E: Int, Error {
    case a = 0, b = 5, c = 1000
}

func probe_Foundation_NSError_c6_enum_int_raw_other(_ r: Recorder) {
    r.record("codes", [PE_c6_enum_int_raw_other_E.a, .b, .c].map { ($0 as NSError).code })
}
