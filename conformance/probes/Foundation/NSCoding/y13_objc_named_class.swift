// SPDX-License-Identifier: Apache-2.0
// Y13: NSStringFromClass of a class declared with an @objc name.
import Foundation
import ProbeKit

@objc(NSCProbeNamedY13)
final class NSC_y13_objc_named_class_Named: NSObject {}

func probe_Foundation_NSCoding_y13_objc_named_class(_ r: Recorder) {
    r.record("name", NSStringFromClass(NSC_y13_objc_named_class_Named.self))
}
