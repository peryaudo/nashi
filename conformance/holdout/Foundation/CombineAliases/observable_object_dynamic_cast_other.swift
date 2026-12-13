// SPDX-License-Identifier: Apache-2.0
// A dynamic cast to the Foundation name for an NSObject subclass and for values that do not conform.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_observable_object_dynamic_cast_other(_ r: Recorder) {
    final class Model: NSObject, ObservableObject {}
    let values: [Any] = [NSObject(), 3, Model(), "s"]
    r.record("conforms", values.map { $0 is any ObservableObject })
}
