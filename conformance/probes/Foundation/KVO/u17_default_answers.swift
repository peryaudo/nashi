// SPDX-License-Identifier: Apache-2.0
// U17: the default answers of the two class methods for a class with no customization.
import Foundation
import ProbeKit

private final class Model: NSObject {
    @objc dynamic var value: Int = 1
    @objc dynamic var other: Int = 100
    @objc dynamic var name: String = "n"
    @objc dynamic var label: String? = nil
}

func probe_Foundation_KVO_u17_default_answers(_ r: Recorder) {
    r.record("auto_x", Model.automaticallyNotifiesObservers(forKey: "x"))
    r.record("auto_value", Model.automaticallyNotifiesObservers(forKey: "value"))
    r.record("root_auto", NSObject.automaticallyNotifiesObservers(forKey: "x"))
    r.record("paths_x", Model.keyPathsForValuesAffectingValue(forKey: "x").sorted())
    r.record("root_paths", NSObject.keyPathsForValuesAffectingValue(forKey: "x").sorted())
}
