// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_repeated_day_unset_vs_false_equality(_ r: Recorder) {
    let unset = DateComponents(year: 2024)
    var f = DateComponents(year: 2024)
    f.isRepeatedDay = false
    var t = DateComponents(year: 2024)
    t.isRepeatedDay = true
    r.record("unsetEqualsFalse", unset == f)
    r.record("unsetEqualsTrue", unset == t)
    r.record("falseEqualsTrue", f == t)
    let nu = NSDateComponents(); nu.year = 2024
    let nf = NSDateComponents(); nf.year = 2024; nf.isRepeatedDay = false
    r.record("nsUnsetEqualsFalse", nu.isEqual(nf))
}
