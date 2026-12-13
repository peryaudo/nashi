// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_region_hierarchy_other(_ r: Recorder) {
    for s in ["DE", "JP", "BR", "142", "053", "UN"] {
        let g = Locale.Region(s)
        r.record("i:" + s, ["\(g.containingRegion?.identifier ?? "nil")", "\(g.continent?.identifier ?? "nil")", "\(g.subcontinent?.identifier ?? "nil")", "\(g.category.map { "\($0)" } ?? "nil")", g.subRegions.map { $0.identifier }.joined(separator: ",")])
    }
}
