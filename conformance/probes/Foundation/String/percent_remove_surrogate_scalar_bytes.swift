// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_surrogate_scalar_bytes(_ r: Recorder) {
    r.record("highSurrogate", "x%ED%AF%BFy".removingPercentEncoding)
    r.record("lowSurrogate", "%ED%BF%BF".removingPercentEncoding)
}
