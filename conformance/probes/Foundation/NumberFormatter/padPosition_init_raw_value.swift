// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_padPosition_init_raw_value(_ r: Recorder) {
    r.record("beforePrefixRoundTrip", NumberFormatter.PadPosition(rawValue: NumberFormatter.PadPosition.beforePrefix.rawValue) == .beforePrefix)
    r.record("afterSuffixRoundTrip", NumberFormatter.PadPosition(rawValue: NumberFormatter.PadPosition.afterSuffix.rawValue) == .afterSuffix)
}
