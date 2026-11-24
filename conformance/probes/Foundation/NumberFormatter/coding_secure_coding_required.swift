// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_coding_secure_coding_required(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    var outcome = "archived"
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: true)
    } catch {
        outcome = "threw"
    }
    r.record("outcome", outcome)
}
