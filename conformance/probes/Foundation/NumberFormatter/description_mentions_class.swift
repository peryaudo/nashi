// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_description_mentions_class(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("containsClassName", f.description.contains("NumberFormatter"))
    r.record("reflectingMatchesDebug", String(reflecting: f) == f.debugDescription)
}
