// SPDX-License-Identifier: Apache-2.0
// Y13: NSStringFromClass of a class declared with an @objc name.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

@objc(NSCOtherNamedY13)
final class NSC_y13_objc_named_class_other_Named: NSObject {}

func probe_Foundation_NSCoding_y13_objc_named_class_other(_ r: Recorder) {
    r.record("name", NSStringFromClass(NSC_y13_objc_named_class_other_Named.self))
}
