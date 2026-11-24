// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_padPosition_init_raw_value_unknown(_ r: Recorder) {
    r.record("four", NumberFormatter.PadPosition(rawValue: 4)?.rawValue)
    r.record("large", NumberFormatter.PadPosition(rawValue: 99)?.rawValue)
}
