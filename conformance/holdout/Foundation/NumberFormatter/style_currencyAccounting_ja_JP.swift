// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_currencyAccounting_ja_JP(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.numberStyle = .currencyAccounting
    r.record("string", f.string(from: -9876.543))
}
