// SPDX-License-Identifier: Apache-2.0
// U3: the value of zeroPadsFractionDigits on a fresh formatter.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_default_zeroPadsFractionDigits(_ r: Recorder) {
    let f = ByteCountFormatter()
    r.record("zeroPadsFractionDigits", f.zeroPadsFractionDigits)
}
