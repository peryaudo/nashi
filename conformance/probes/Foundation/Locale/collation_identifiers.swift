// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_collation_identifiers(_ r: Recorder) {
    for s in ["en_US", "en_US@collation=phonebook", "de_DE@collation=phonebook", "zh@collation=pinyin", "en_US@co=phonetic", "en-u-co-pinyin", "", "xx_YY"] {
        let l = Locale(identifier: s)
        r.record("i:" + s, ["\(l.collationIdentifier ?? "nil")", "\(l.collatorIdentifier ?? "nil")", l.collation.identifier])
    }
}
