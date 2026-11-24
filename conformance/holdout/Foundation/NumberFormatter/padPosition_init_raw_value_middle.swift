// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_padPosition_init_raw_value_middle(_ r: Recorder) {
    r.record("afterPrefixRoundTrip", NumberFormatter.PadPosition(rawValue: NumberFormatter.PadPosition.afterPrefix.rawValue) == .afterPrefix)
    r.record("twelve", NumberFormatter.PadPosition(rawValue: 12)?.rawValue)
}
