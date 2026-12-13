// SPDX-License-Identifier: Apache-2.0
// init(floatLiteral:) against init(_: Double) (U17).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_floatliteral_direct(_ r: Recorder) {
    let v: Double = 1234.5678
    r.record("literal", Decimal(floatLiteral: v).description)
    r.record("double", Decimal(v).description)
    r.record("same", Decimal(floatLiteral: v) == Decimal(v))
}
