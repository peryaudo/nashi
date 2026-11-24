// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSize_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.groupingSize = 2
    r.record("pairs", f.number(from: "1,23,45")?.doubleValue)
    r.record("triples", f.number(from: "12,345")?.doubleValue)
}
