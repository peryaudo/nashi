// SPDX-License-Identifier: Apache-2.0
// init(integerLiteral:) of the extremes of Int.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_integerliteral_extremes(_ r: Recorder) {
    r.record("min", Decimal(integerLiteral: Int.min).description)
    r.record("max", Decimal(integerLiteral: Int.max).description)
}
