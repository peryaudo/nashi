// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_localizedStandardContains_empty(_ r: Recorder) {
    r.record("emptyNeedle", "abc".localizedStandardContains(""))
    r.record("emptyReceiver", "".localizedStandardContains("abc"))
    r.record("bothEmpty", "".localizedStandardContains(""))
}
