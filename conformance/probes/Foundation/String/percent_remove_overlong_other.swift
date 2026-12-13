// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_overlong_other(_ r: Recorder) {
    r.record("slash", "%C0%80".removingPercentEncoding)
    r.record("twoByteOverlong", "a%C1%BFb".removingPercentEncoding)
}
