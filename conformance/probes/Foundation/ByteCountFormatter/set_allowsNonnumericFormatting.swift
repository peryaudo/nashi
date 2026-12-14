// SPDX-License-Identifier: Apache-2.0
// allowsNonnumericFormatting reads back what was written, both values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_set_allowsNonnumericFormatting(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.allowsNonnumericFormatting = false
    r.record("afterFalse", f.allowsNonnumericFormatting)
    f.allowsNonnumericFormatting = true
    r.record("afterTrue", f.allowsNonnumericFormatting)
    f.allowsNonnumericFormatting = false
    r.record("afterSecondFalse", f.allowsNonnumericFormatting)
}
