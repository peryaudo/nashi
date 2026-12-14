// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_string_literal_collation(_ r: Recorder) {
    for identifier in ["sv_SE", "de_DE"] {
        let comparator = String.Comparator(options: [.literal], locale: Locale(identifier: identifier))
        r.record(identifier, comparator.compare("ä", "z").rawValue)
    }
}
