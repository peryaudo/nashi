// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_init_raw_value_scientific(_ r: Recorder) {
    r.record("scientificRoundTrip", NumberFormatter.Style(rawValue: NumberFormatter.Style.scientific.rawValue) == .scientific)
    r.record("eleven", NumberFormatter.Style(rawValue: 11)?.rawValue)
}
