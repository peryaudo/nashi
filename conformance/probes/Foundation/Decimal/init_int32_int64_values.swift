// SPDX-License-Identifier: Apache-2.0
// init(_:) of ordinary Int32 and Int64 values.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_int32_int64_values(_ r: Recorder) {
    let a: Int32 = 1000000000
    r.record("a", Decimal(a).description)
    let b: Int64 = -9000000000000
    r.record("b", Decimal(b).description)
}
