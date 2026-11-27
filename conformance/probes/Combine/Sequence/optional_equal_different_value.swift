// SPDX-License-Identifier: Apache-2.0
// Two optional publishers of different values are not equal.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_equal_different_value(_ r: Recorder) {
    r.record("equal", Optional<Int>.Publisher(5) == Optional<Int>.Publisher(6))
    r.record("not equal", Optional<Int>.Publisher(5) != Optional<Int>.Publisher(6))
}
