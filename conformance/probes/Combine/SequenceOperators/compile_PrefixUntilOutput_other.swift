// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.PrefixUntilOutput.other has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_PrefixUntilOutput_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.PrefixUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Never>>) -> PassthroughSubject<String, Never> = { $0.other }
    _ = get
    r.record("compiles", true)
}
