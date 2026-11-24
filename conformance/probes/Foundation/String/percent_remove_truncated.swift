// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_truncated(_ r: Recorder) {
    r.record("oneDigit", "abc%2".removingPercentEncoding)
    r.record("lonePercent", "100%".removingPercentEncoding)
}
