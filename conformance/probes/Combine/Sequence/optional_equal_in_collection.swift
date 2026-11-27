// SPDX-License-Identifier: Apache-2.0
// An array of optional publishers finds one by equality.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_equal_in_collection(_ r: Recorder) {
    r.record("index", [Optional<Int>.Publisher(1), Optional<Int>.Publisher(nil), Optional<Int>.Publisher(3)].firstIndex(of: Optional<Int>.Publisher(nil)))
}
