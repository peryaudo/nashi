// SPDX-License-Identifier: Apache-2.0
// Two optional publishers of nil are equal, and one of nil differs from one with a value.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_equal_nil(_ r: Recorder) {
    r.record("nil and nil", Optional<Int>.Publisher(nil) == Optional<Int>.Publisher(nil))
    r.record("nil and value", Optional<Int>.Publisher(nil) == Optional<Int>.Publisher(5))
}
