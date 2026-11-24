// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_basic(_ r: Recorder) {
    r.record("value", "a%20b%2Fc".removingPercentEncoding)
}
