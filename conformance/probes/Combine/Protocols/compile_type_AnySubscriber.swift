// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure AnySubscriber, generic over an input and an Error.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_type_AnySubscriber(_ r: Recorder) {
    struct Plain: Error {}
    let first: AnySubscriber<Int, Never>.Type = AnySubscriber<Int, Never>.self
    let second: AnySubscriber<String, Plain>.Type = AnySubscriber<String, Plain>.self
    _ = (first, second)
    r.record("compiles", true)
}
