// SPDX-License-Identifier: Apache-2.0
// A dynamic cast to the Foundation name tells a conforming class from a class that does not conform.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_observable_object_dynamic_cast(_ r: Recorder) {
    final class Model: ObservableObject {}
    final class Plain {}
    let values: [Any] = [Model(), Plain()]
    r.record("conforms", values.map { $0 is any ObservableObject })
}
