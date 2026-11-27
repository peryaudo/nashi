// SPDX-License-Identifier: Apache-2.0
// The publisher an optional gives holds that optional.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_publisher_property_output(_ r: Recorder) {
    r.record("some", (5 as Int?).publisher.output)
    r.record("none", (nil as Int?).publisher.output)
}
