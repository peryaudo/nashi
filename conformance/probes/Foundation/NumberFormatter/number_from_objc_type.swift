// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_objc_type(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("integer", f.number(from: "42").map { String(cString: $0.objCType) })
    r.record("fraction", f.number(from: "42.0").map { String(cString: $0.objCType) })
    r.record("half", f.number(from: "42.5").map { String(cString: $0.objCType) })
}
