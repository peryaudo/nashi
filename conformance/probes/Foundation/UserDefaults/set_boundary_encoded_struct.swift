// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct BoundaryDefaultsValue: Encodable {
    let value: Int
}

func probe_Foundation_UserDefaults_set_boundary_encoded_struct(_ r: Recorder) {
    let defaults = UserDefaults(suiteName: "nashi.defaults.set_boundary_encoded_struct")!
    let key = "value"
    defer { defaults.removeObject(forKey: key) }
    let value = try! PropertyListEncoder().encode(BoundaryDefaultsValue(value: 7))
    defaults.set(value as Any, forKey: key)
    r.record("roundTrips", defaults.object(forKey: key) as? Data == value)
}
