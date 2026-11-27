// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.mapError(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_map_error(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        struct Fault: Error, Equatable {
            var code: Int
        }
        let publisher: Result<Int, Fault>.Publisher = Result<Int, Oops>.Publisher(.failure(.boom)).mapError { x in return Fault(code: x == .boom ? 1 : 2) }
        _ = publisher
    }
    r.record("compiles", true)
}
