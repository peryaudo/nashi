// SPDX-License-Identifier: Apache-2.0
// Interaction: appending after a reservation.
import Foundation
import ProbeKit

func probe_Foundation_Data_reserve_capacity_then_append(_ r: Recorder) {
    var d = Data()
    d.reserveCapacity(64)
    d.append(Data([1, 2, 3]))
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
