// SPDX-License-Identifier: Apache-2.0
// init(integerLiteral:) and a literal of the type (U17).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_init_integerliteral_direct(_ r: Recorder) {
    let x: Decimal = 12
    r.record("literal", x.description)
    r.record("direct", Decimal(integerLiteral: -34).description)
    r.record("zero", Decimal(integerLiteral: 0).description)
}
