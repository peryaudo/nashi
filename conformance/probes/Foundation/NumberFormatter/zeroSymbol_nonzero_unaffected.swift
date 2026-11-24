// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_zeroSymbol_nonzero_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.zeroSymbol = "-"
    r.record("strings", [1.0, -1.0, 0.5].map { f.string(from: NSNumber(value: $0)) })
}
