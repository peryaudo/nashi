// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_surrogate_bytes(_ r: Recorder) {
    r.record("value", "%ED%A0%80".removingPercentEncoding)
}
