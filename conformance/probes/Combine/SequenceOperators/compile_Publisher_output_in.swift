// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.output(in:) takes any range expression over Int and returns Publishers.Output over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_output_in(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Output<PassthroughSubject<Int, Oops>> = upstream.output(in: 1...3)
        _ = publisher
    }
    func generic<P: Publisher, R: RangeExpression>(_ upstream: P, _ range: R) -> Publishers.Output<P> where R.Bound == Int { upstream.output(in: range) }
    r.record("compiles", true)
}
