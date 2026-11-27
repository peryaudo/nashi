// SPDX-License-Identifier: Apache-2.0
// Compile probe: encode(into:) takes an encoder and can throw, where output and failure can be coded.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Recording_encode_into(_ r: Recorder) {
    struct Coded: Error, Codable {}
    let encode: (Record<Int, Coded>.Recording) -> (any Encoder) throws -> Void = Record<Int, Coded>.Recording.encode(into:)
    _ = encode
    r.record("compiles", true)
}
