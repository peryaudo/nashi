// SPDX-License-Identifier: Apache-2.0
// A2/D2: the default implementations read the named class methods.
import Foundation
import ProbeKit

private final class Named: NSObject {
    @objc class func automaticallyNotifiesObserversOfValue() -> Bool { false }
    @objc class func keyPathsForValuesAffectingFullName() -> Set<String> { ["first", "last"] }
}

func probe_Foundation_KVO_a2_default_reads_class_methods(_ r: Recorder) {
    r.record("auto_value", Named.automaticallyNotifiesObservers(forKey: "value"))
    r.record("auto_other", Named.automaticallyNotifiesObservers(forKey: "other"))
    r.record("paths_full", Named.keyPathsForValuesAffectingValue(forKey: "fullName").sorted())
    r.record("paths_other", Named.keyPathsForValuesAffectingValue(forKey: "other").sorted())
}
