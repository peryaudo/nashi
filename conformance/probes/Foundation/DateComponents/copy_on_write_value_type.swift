// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_copy_on_write_value_type(_ r: Recorder) {
    var a = DateComponents(year: 2024)
    let b = a
    a.year = 1999
    a.month = 5
    r.record("originalYear", b.year)
    r.record("originalMonth", b.month)
    r.record("mutatedYear", a.year)
}
