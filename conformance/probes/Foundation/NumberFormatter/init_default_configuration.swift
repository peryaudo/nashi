// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_init_default_configuration(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("positiveFormat", f.positiveFormat)
    r.record("negativeFormat", f.negativeFormat)
    r.record("usesGroupingSeparator", f.usesGroupingSeparator)
    r.record("allowsFloats", f.allowsFloats)
}
