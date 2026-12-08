// SPDX-License-Identifier: Apache-2.0
// U30: rawValue of .reverse.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u30_raw_reverse(_ r: Recorder) {
    r.record("raw", NSAttributedString.EnumerationOptions.reverse.rawValue)
}
