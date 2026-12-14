// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_coding_secure_keyed_encode(_ r: Recorder) {
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: DateFormatter(), requiringSecureCoding: true)
        r.record("outcome", "encoded")
    } catch {
        r.record("outcome", "threw")
    }
}
