// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_copy_is_distinct_and_independent(_ r: Recorder) {
    let n = NSDateComponents()
    n.year = 2024
    let c = n.copy() as! NSDateComponents
    r.record("identical", c === n)
    r.record("equal", c.isEqual(n))
    c.year = 1999
    r.record("originalYear", n.year)
    r.record("copyYear", c.year)
}
