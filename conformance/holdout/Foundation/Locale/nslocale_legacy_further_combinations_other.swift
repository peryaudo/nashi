// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_legacy_further_combinations_other(_ r: Recorder) {
    for s in ["sh-Cyrl-YU", "sh_Latn_YU", "no_Latn_DK", "no-Latn-SJ", "id-Latn-MY", "iw-Hebr-US", "jw-Latn-ID", "mo-Cyrl-RO"] {
        let n = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [n.localeIdentifier, n.languageIdentifier, n.languageCode, "\(n.scriptCode ?? "nil")", "\(n.regionCode ?? "nil")"])
    }
}
