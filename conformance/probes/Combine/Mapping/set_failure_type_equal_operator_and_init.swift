// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a SetFailureType publisher the operator returned equals one made with the initializer over an equal upstream, also after two uses of the operator.
import Combine
import ProbeKit

func probe_Combine_Mapping_set_failure_type_equal_operator_and_init(_ r: Recorder) {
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
    let made = Publishers.SetFailureType<Publishers.Sequence<[Int], Never>, Oops>(upstream: Publishers.Sequence<[Int], Never>(sequence: [1, 2]))
    let operated: Publishers.SetFailureType<Publishers.Sequence<[Int], Never>, Oops> = Publishers.Sequence<[Int], Never>(sequence: [1, 2]).setFailureType(to: Oops.self)
    let twice: Publishers.SetFailureType<Publishers.Sequence<[Int], Never>, Oops> = Publishers.SetFailureType<Publishers.Sequence<[Int], Never>, Other>(upstream: Publishers.Sequence<[Int], Never>(sequence: [1, 2])).setFailureType(to: Oops.self)
    r.record("operator equals initializer", operated == made)
    r.record("two uses equal initializer", twice == made)
}
