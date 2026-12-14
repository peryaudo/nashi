// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_selector_names_optioned(_ r: Recorder) {
    let predicate = NSPredicate(format: "name BEGINSWITH[c] 'ab'") as! NSComparisonPredicate
    r.record("name", predicate.customSelector.map(NSStringFromSelector))
}
