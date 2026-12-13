// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_cmn_regions_and_scripts(_ r: Recorder) {
    let inputs: [String] = ["cmn", "cmn_CN", "cmn-CN", "cmn_HK", "cmn-TW", "cmn_US", "cmn_Hans", "cmn_Hant", "cmn_Hans_CN", "cmn_Hant_CN", "cmn_Hans_TW", "cmn-Hant-TW", "cmn_Hant_HK"]
    for s in inputs {
        r.record("c:" + s, Locale.canonicalIdentifier(from: s))
        r.record("l:" + s, Locale.canonicalLanguageIdentifier(from: s))
        r.record("nc:" + s, NSLocale.canonicalLocaleIdentifier(from: s))
        r.record("nl:" + s, NSLocale.canonicalLanguageIdentifier(from: s))
    }
}
