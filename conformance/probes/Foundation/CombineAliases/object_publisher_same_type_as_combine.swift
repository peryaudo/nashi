// SPDX-License-Identifier: Apache-2.0
// U3: whether a model declared with the Foundation name has Combine's ObservableObjectPublisher.
import Foundation
import Combine
import ProbeKit

func probe_Foundation_CombineAliases_object_publisher_same_type_as_combine(_ r: Recorder) {
    final class Model: Foundation.ObservableObject {}
    r.record("equal", Model.ObjectWillChangePublisher.self == ObservableObjectPublisher.self)
}
