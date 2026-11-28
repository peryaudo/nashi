// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.DropUntilOutput.other has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_DropUntilOutput_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.DropUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>) -> PassthroughSubject<String, Oops> = { $0.other }
    _ = get
    r.record("compiles", true)
}
