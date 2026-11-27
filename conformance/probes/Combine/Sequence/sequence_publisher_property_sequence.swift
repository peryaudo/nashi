// SPDX-License-Identifier: Apache-2.0
// The publisher a sequence gives holds that sequence.
import Combine
import ProbeKit

func probe_Combine_Sequence_sequence_publisher_property_sequence(_ r: Recorder) {
    r.record("sequence", [7, 8].publisher.sequence)
}
