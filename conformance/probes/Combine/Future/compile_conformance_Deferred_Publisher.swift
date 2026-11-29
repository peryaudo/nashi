// SPDX-License-Identifier: Apache-2.0
// Compile probe: Deferred conforms to Publisher with the Output and Failure of the publisher it makes.
import Combine
import ProbeKit

func probe_Combine_Future_compile_conformance_Deferred_Publisher(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func check<P: Publisher>(_: P.Type) -> Bool where P.Output == Int, P.Failure == TheError {
        return true
    }
    r.record("compiles", check(Deferred<Future<Int, TheError>>.self))
}
