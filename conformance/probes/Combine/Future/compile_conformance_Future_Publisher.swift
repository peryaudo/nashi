// SPDX-License-Identifier: Apache-2.0
// Compile probe: Future conforms to Publisher with its generic parameters as Output and Failure.
import Combine
import ProbeKit

func probe_Combine_Future_compile_conformance_Future_Publisher(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func check<P: Publisher>(_: P.Type) -> Bool where P.Output == Int, P.Failure == TheError {
        return true
    }
    r.record("compiles", check(Future<Int, TheError>.self))
}
