// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_copy_on_write_after_bridge(_ r: Recorder) {
    let n = NSDateComponents()
    n.year = 2024
    let c = n as DateComponents
    n.year = 1999
    r.record("valueYear", c.year)
    r.record("objectYear", n.year)
    var d = c
    d.year = 5
    r.record("sourceValueYear", c.year)
}
