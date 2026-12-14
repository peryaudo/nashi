// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_set_boundary_archived_object(_ r: Recorder) {
    let defaults = UserDefaults(suiteName: "nashi.defaults.set_boundary_archived_object")!
    let key = "value"
    defer { defaults.removeObject(forKey: key) }
    let object = NSString(string: "value")
    let value = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    defaults.set(value as Any, forKey: key)
    r.record("roundTrips", defaults.object(forKey: key) as? Data == value)
}
