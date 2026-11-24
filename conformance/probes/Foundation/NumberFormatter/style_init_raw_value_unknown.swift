// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_init_raw_value_unknown(_ r: Recorder) {
    r.record("seven", NumberFormatter.Style(rawValue: 7)?.rawValue)
    r.record("large", NumberFormatter.Style(rawValue: 4096)?.rawValue)
}
