// SPDX-License-Identifier: Apache-2.0
// Setting count from 2 to 500: the first bytes stay and the rest are equal to one another.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_set_grow_large(_ r: Recorder) {
    var d = Data([8, 9])
    d.count = 500
    r.record("count", d.count)
    r.record("head", Array(d.prefix(3)))
    r.record("tailAllZero", d.dropFirst(2).allSatisfy { $0 == 0 })
}
