// SPDX-License-Identifier: Apache-2.0
// Compound operators past the limits.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compound_overflow(_ r: Recorder) {
    var a = Decimal.greatestFiniteMagnitude
    a += Decimal.greatestFiniteMagnitude
    r.record("add", a.description)
    var b = Decimal.leastFiniteMagnitude
    b -= Decimal.greatestFiniteMagnitude
    r.record("subtract", b.description)
    var c = Decimal.greatestFiniteMagnitude
    c *= 100
    r.record("multiply", c.description)
}
