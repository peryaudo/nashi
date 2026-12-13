// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_available_identifiers_pair_counts(_ r: Recorder) {
    let swiftIDs = Locale.availableIdentifiers
    let nsIDs = NSLocale.availableLocaleIdentifiers
    r.record("swiftCount", swiftIDs.count)
    r.record("nsCount", nsIDs.count)
    r.record("sameOrder", swiftIDs == nsIDs)
    r.record("sameSorted", swiftIDs.sorted() == nsIDs.sorted())
    r.record("swiftUnique", Set(swiftIDs).count)
    r.record("nsUnique", Set(nsIDs).count)
}
