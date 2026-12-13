// SPDX-License-Identifier: Apache-2.0
// AnyHashable of a Decimal and of an equal NSDecimalNumber (U11).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_bridge_anyhashable(_ r: Recorder) {
    let a = AnyHashable(Decimal(1))
    let b = AnyHashable(NSDecimalNumber(value: 1))
    r.record("equal", a == b)
    r.record("set_count", Set([a, b]).count)
}
