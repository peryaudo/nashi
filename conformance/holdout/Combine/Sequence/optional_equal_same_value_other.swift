// SPDX-License-Identifier: Apache-2.0
// Two optional publishers of equal values are equal.
// The public set observes the same behavior with other inputs in optional_equal_same_value.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_equal_same_value_other(_ r: Recorder) {
    r.record("equal", Optional<String>.Publisher("a") == Optional<String>.Publisher("a"))
}
