// SPDX-License-Identifier: Apache-2.0
// Compile probe: Deferred { Just(1) } builds with the generic parameter inferred and is a Deferred<Just<Int>> (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Future_compile_deferred_inferred(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let make = { () -> Deferred<Just<Int>> in
        let deferred = Deferred { Just(1) }
        return deferred
    }
    _ = make
    r.record("compiles", true)
}
