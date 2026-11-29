// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether Optional.Publisher.output(in:) returns when a range from zero without an upper bound reaches it through a generic RangeExpression parameter (B11).
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_op_output_in_from_zero_generic(_ r: Recorder) {
    func outputIn<R: RangeExpression>(_ publisher: Optional<Int>.Publisher, _ range: R) -> Optional<Int>.Publisher where R.Bound == Int {
        publisher.output(in: range)
    }
    let publisher: Optional<Int>.Publisher = outputIn(Optional<Int>.Publisher(5), 0...)
    r.record("returned", true)
    r.record("stored", publisher.output)
}
