// SPDX-License-Identifier: Apache-2.0
// Compile probe: A Future can be the value of a variable of the type any Publisher<Int, TheError> (memo item K4).
import Combine
import ProbeKit

func probe_Combine_Future_compile_existential(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let wrap: (Future<Int, TheError>) -> any Publisher<Int, TheError> = { future in
        let erased: any Publisher<Int, TheError> = future
        return erased
    }
    _ = wrap
    r.record("compiles", true)
}
