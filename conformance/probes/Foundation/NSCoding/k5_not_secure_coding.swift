// SPDX-License-Identifier: Apache-2.0
// K5: NSNotification, DateFormatter and NumberFormatter tested with `is NSSecureCoding.Type`.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k5_not_secure_coding(_ r: Recorder) {
    let classes: [(String, AnyClass)] = [("NSNotification", NSNotification.self), ("DateFormatter", DateFormatter.self), ("NumberFormatter", NumberFormatter.self)]
    var out: [String: Bool] = [:]
    for (name, cls) in classes { out[name] = cls is NSSecureCoding.Type }
    r.record("is_secure_coding_type", out)
}
