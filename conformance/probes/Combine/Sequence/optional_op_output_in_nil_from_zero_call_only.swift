// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether Optional.Publisher.output(in:) returns, for a receiver made from nil and a range from zero without an upper bound, and what the publisher it returns holds (B12).
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_op_output_in_nil_from_zero_call_only(_ r: Recorder) {
    let publisher: Optional<Int>.Publisher = Optional<Int>.Publisher(nil).output(in: 0...)
    r.record("returned", true)
    r.record("stored", publisher.output)
}
