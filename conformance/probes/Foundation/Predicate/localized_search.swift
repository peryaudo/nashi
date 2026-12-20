// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Predicate_localized_search(_ r: Recorder) {
    let predicate = #Predicate<String> { $0.localizedStandardContains("cafe") }
    r.record("results", ["cafeteria", "CAFE", "café", "CAFÉ", "tea", ""].map { try? predicate.evaluate($0) })
}
