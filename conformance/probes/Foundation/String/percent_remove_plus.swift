// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_plus(_ r: Recorder) {
    r.record("value", "a+b".removingPercentEncoding)
}
