// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.DropUntilOutput.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_DropUntilOutput_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.DropUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
