// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_init_raw_value(_ r: Recorder) {
    r.record("zeroIsNone", NumberFormatter.Style(rawValue: 0) == NumberFormatter.Style.none)
    r.record("decimalRoundTrip", NumberFormatter.Style(rawValue: NumberFormatter.Style.decimal.rawValue) == .decimal)
    r.record("accountingRoundTrip", NumberFormatter.Style(rawValue: NumberFormatter.Style.currencyAccounting.rawValue) == .currencyAccounting)
}
