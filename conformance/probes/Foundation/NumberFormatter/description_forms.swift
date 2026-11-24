// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_description_forms(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("isEmpty", f.description.isEmpty)
    r.record("describingMatches", String(describing: f) == f.description)
    r.record("debugIsEmpty", f.debugDescription.isEmpty)
}
