// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_region_categories(_ r: Recorder) {
    let cats: [(String, Locale.Region.Category)] = [("world", .world), ("continent", .continent), ("subcontinent", .subcontinent), ("territory", .territory), ("grouping", .grouping)]
    for (n, c) in cats {
        r.record("iso:" + n, Locale.Region.isoRegions(ofCategory: c).map { $0.identifier })
        r.record("sub001:" + n, Locale.Region("001").subRegions(ofCategory: c).map { $0.identifier })
        r.record("sub019:" + n, Locale.Region("019").subRegions(ofCategory: c).map { $0.identifier })
        r.record("subUS:" + n, Locale.Region("US").subRegions(ofCategory: c).map { $0.identifier })
        r.record("equal:" + n, c == Locale.Region.Category.world)
    }
}
