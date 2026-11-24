// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_single_pass(_ r: Recorder) {
    r.record("value", "%2541".removingPercentEncoding)
}
