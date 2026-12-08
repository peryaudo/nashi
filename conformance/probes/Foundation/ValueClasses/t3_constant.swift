// SPDX-License-Identifier: Apache-2.0
// T3: NSTimeIntervalSince1970: the value, and == 978307200.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t3_constant(_ r: Recorder) {
    r.record("value", NSTimeIntervalSince1970)
    r.record("is_978307200", NSTimeIntervalSince1970 == 978307200)
}
