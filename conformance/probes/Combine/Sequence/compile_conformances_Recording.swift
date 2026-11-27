// SPDX-License-Identifier: Apache-2.0
// Compile probe: Record.Recording is Encodable and Decodable when its output and its failure type can be coded.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_conformances_Recording(_ r: Recorder) {
    struct Coded: Error, Codable {}
    func coded<T: Encodable & Decodable>(_: T.Type) {}
    coded(Record<Int, Coded>.Recording.self)
    let encode: (Record<Int, Coded>.Recording) -> (any Encoder) throws -> Void = Record<Int, Coded>.Recording.encode(to:)
    let decode: (any Decoder) throws -> Record<Int, Coded>.Recording = Record<Int, Coded>.Recording.init(from:)
    _ = (encode, decode)
    r.record("compiles", true)
}
