// SPDX-License-Identifier: Apache-2.0
// K2: isEqual(_:) called on a class.
import Foundation
import ProbeKit

private final class Sub: NSObject {}

func probe_Foundation_NSObject_k2_class_is_equal(_ r: Recorder) {
    r.record("self_equal", Sub.isEqual(Sub.self))
}
