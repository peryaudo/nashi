// SPDX-License-Identifier: Apache-2.0
// K2: isKind(of:) called on a class.
import Foundation
import ProbeKit

private final class Sub: NSObject {}

func probe_Foundation_NSObject_k2_class_is_kind(_ r: Recorder) {
    r.record("accepted", Sub.isKind(of: NSObject.self))
}
