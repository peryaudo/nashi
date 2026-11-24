// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_bad_tail(_ r: Recorder) {
    r.record("value", "ok%4".removingPercentEncoding)
    r.record("badSecondDigit", "ok%4g".removingPercentEncoding)
}
