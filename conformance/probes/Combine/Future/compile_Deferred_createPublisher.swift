// SPDX-License-Identifier: Apache-2.0
// Compile probe: Deferred.createPublisher is a property of the type () -> DeferredPublisher (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Future_compile_Deferred_createPublisher(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let read: (Deferred<Just<Int>>) -> () -> Just<Int> = { deferred in
        return deferred.createPublisher
    }
    _ = read
    r.record("compiles", true)
}
