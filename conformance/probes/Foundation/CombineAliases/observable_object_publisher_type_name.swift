// SPDX-License-Identifier: Apache-2.0
// U3: the type of objectWillChange of a class that conforms through the Foundation name.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_observable_object_publisher_type_name(_ r: Recorder) {
    final class Model: ObservableObject {}
    r.record("reflecting", String(reflecting: Model.ObjectWillChangePublisher.self))
}
