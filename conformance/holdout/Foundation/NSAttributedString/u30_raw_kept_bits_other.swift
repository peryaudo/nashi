// SPDX-License-Identifier: Apache-2.0
// U30: the behavior of the public probe u30_raw_kept_bits, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u30_raw_kept_bits_other(_ r: Recorder) {
    r.record("raw", NSAttributedString.EnumerationOptions(rawValue: 12).rawValue)
}
