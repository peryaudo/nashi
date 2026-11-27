// SPDX-License-Identifier: Apache-2.0
// Documented: that two SetFailureType publishers are not equal when their upstream publishers differ.
import Combine
import ProbeKit

func probe_Combine_Mapping_set_failure_type_equal_different(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    enum Other: Error, Equatable {
        case fromBoom
        case fromBang
    }
    struct Roll {
        let die: Int
        let name: String
        let up: Bool
    }
    let one = Publishers.SetFailureType<Just<Int>, Oops>(upstream: Just(1))
    let two = Publishers.SetFailureType<Just<Int>, Oops>(upstream: Just(2))
    r.record("equal", one == two)
    r.record("not equal", one != two)
}
