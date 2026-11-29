// SPDX-License-Identifier: Apache-2.0
// Compile probe: Future has init(_:) taking an escaping closure that receives an escaping promise (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Future_compile_Future_init(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let make: (@escaping (@escaping (Result<Int, Never>) -> Void) -> Void) -> Future<Int, Never> = Future<Int, Never>.init(_:)
    _ = make
    r.record("compiles", true)
}
