// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortDescriptor through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSortDescriptor_other(_ r: Recorder) {
    r.record("name", String(describing: NSSortDescriptor.self))
}
