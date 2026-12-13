// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_bridge_array_of_values(_ r: Recorder) {
    let values = [DateComponents(year: 1), DateComponents(year: 2)]
    let array = values as NSArray
    r.record("count", array.count)
    let first = array[0] as! NSDateComponents
    r.record("firstYear", first.year)
    let back = array as! [DateComponents]
    r.record("equal", back == values)
}
