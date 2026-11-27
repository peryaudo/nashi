// SPDX-License-Identifier: Apache-2.0
// Documented: that two SetFailureType publishers are equal when their upstream publishers are.
// The public set observes the same behavior with other inputs in set_failure_type_equal_same.
import Combine
import ProbeKit

func probe_Combine_Mapping_set_failure_type_equal_same_other(_ r: Recorder) {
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
    let one = Publishers.SetFailureType<Just<String>, Oops>(upstream: Just("k"))
    let two = Publishers.SetFailureType<Just<String>, Oops>(upstream: Just("k"))
    r.record("equal", one == two)
    r.record("not equal", one != two)
}
