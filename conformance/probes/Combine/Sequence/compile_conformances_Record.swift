// SPDX-License-Identifier: Apache-2.0
// Compile probe: Record is a Publisher of its output with its failure type, also where neither can be coded, and is Encodable and Decodable when both can.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_conformances_Record(_ r: Recorder) {
    struct Plain {}
    struct Failed: Error {}
    struct Coded: Error, Codable {}
    func publisher<P: Publisher>(_: P.Type) where P.Output == Plain, P.Failure == Failed {}
    publisher(Record<Plain, Failed>.self)
    func coded<T: Encodable & Decodable>(_: T.Type) {}
    coded(Record<Int, Coded>.self)
    let encode: (Record<Int, Coded>) -> (any Encoder) throws -> Void = Record<Int, Coded>.encode(to:)
    let decode: (any Decoder) throws -> Record<Int, Coded> = Record<Int, Coded>.init(from:)
    func attach<S: Subscriber>(_ record: Record<Plain, Failed>, _ subscriber: S) where S.Input == Plain, S.Failure == Failed {
        record.receive(subscriber: subscriber)
    }
    _ = (encode, decode)
    r.record("compiles", true)
}
