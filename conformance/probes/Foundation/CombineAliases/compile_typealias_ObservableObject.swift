// SPDX-License-Identifier: Apache-2.0
// Compile probe: with only Foundation imported, ObservableObject is a conformance and an existential.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_typealias_ObservableObject(_ r: Recorder) {
    final class Model: ObservableObject {}
    let object: any ObservableObject = Model()
    let type: Any.Type = (any ObservableObject).self
    _ = (object, type)
    r.record("compiled", true)
}
