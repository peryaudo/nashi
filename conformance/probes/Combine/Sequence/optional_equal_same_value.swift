// SPDX-License-Identifier: Apache-2.0
// Two optional publishers of equal values are equal.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_equal_same_value(_ r: Recorder) {
    r.record("equal", Optional<Int>.Publisher(5) == Optional<Int>.Publisher(5))
}
