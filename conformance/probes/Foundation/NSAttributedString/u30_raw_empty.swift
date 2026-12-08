// SPDX-License-Identifier: Apache-2.0
// U30: rawValue of the empty option set.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u30_raw_empty(_ r: Recorder) {
    let o: NSAttributedString.EnumerationOptions = []
    r.record("raw", o.rawValue)
}
