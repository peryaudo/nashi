// SPDX-License-Identifier: Apache-2.0
// U30: rawValue of EnumerationOptions(rawValue: 5).
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u30_raw_kept_bits(_ r: Recorder) {
    r.record("raw", NSAttributedString.EnumerationOptions(rawValue: 5).rawValue)
}
