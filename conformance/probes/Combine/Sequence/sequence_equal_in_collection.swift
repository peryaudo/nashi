// SPDX-License-Identifier: Apache-2.0
// An array of sequence publishers finds one by equality.
import Combine
import ProbeKit

func probe_Combine_Sequence_sequence_equal_in_collection(_ r: Recorder) {
    r.record("index", [[1].publisher, [2].publisher, [3].publisher].firstIndex(of: [2].publisher))
}
