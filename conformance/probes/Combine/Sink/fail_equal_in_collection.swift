// SPDX-License-Identifier: Apache-2.0
// Equality of Fail publishers serves the collection algorithms.
import Combine
import ProbeKit

func probe_Combine_Sink_fail_equal_in_collection(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case low
        case high
    }
    let list = [Fail<Int, Oops>(error: .low), Fail<Int, Oops>(error: .low)]
    r.record("contains low", list.contains(Fail<Int, Oops>(error: .low)))
    r.record("contains high", list.contains(Fail<Int, Oops>(error: .high)))
}
