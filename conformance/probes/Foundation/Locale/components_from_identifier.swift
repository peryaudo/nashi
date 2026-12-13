// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_components_from_identifier(_ r: Recorder) {
    let inputs: [String] = ["en_US@calendar=japanese", "zh-Hant-HK", "en_US_POSIX@currency=EUR", ""]
    for s in inputs {
        r.record("i:" + s, Locale.components(fromIdentifier: s))
        r.record("n:" + s, NSLocale.components(fromLocaleIdentifier: s))
    }
}
