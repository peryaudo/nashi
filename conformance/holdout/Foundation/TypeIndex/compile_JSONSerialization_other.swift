// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_JSONSerialization_other(_ r: Recorder) {
    r.record("name", String(describing: JSONSerialization.self))
}
