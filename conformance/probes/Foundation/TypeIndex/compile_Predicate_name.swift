// SPDX-License-Identifier: Apache-2.0
// Compile probe of Predicate through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Predicate_name(_ r: Recorder) {
    r.record("name", String(describing: Predicate<Int>.self))
}
