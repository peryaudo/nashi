// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_variant_codes(_ r: Recorder) {
    for s in ["en_POSIX", "en_US_POSIX", "en_US@va=posix", "en-US-u-va-posix", "ca_ES_VALENCIA", "de_DE_1901", "en_US", ""] {
        let l = Locale(identifier: s)
        r.record("i:" + s, ["\(l.variantCode ?? "nil")", "\(l.variant?.identifier ?? "nil")", l.identifier])
    }
}
