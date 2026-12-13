// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_legacy_further_combinations(_ r: Recorder) {
    for s in ["sh-Cyrl-CS", "sh_Cyrl_CS", "sh-Latn-CS", "no-Latn-NO", "no-Cyrl-NO", "id-Latn-SG", "id_Latn_SG", "id-Latn-ID", "iw-Latn-IL", "tl-Latn-PH", "jw-Latn-SG", "mo-Latn-RO"] {
        let n = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [n.localeIdentifier, n.languageIdentifier, n.languageCode, "\(n.scriptCode ?? "nil")", "\(n.regionCode ?? "nil")"])
    }
}
