// SPDX-License-Identifier: Apache-2.0
// Compile probe: Future<Int, Never> { promise in promise(.success(1)) } builds with a trailing closure (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Future_compile_future_trailing_closure(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let make = { () -> Future<Int, Never> in
        return Future<Int, Never> { promise in promise(.success(1)) }
    }
    _ = make
    r.record("compiles", true)
}
