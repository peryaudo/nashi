// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Predicate_localized_search_empty_needle(_ r: Recorder) {
    let predicate = #Predicate<String> { $0.localizedStandardContains("") }
    r.record("results", ["", "café", "abc"].map { try? predicate.evaluate($0) })
}
