// SPDX-License-Identifier: Apache-2.0
// Compile probe of DateComponents through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DateComponents_other(_ r: Recorder) {
    r.record("name", String(describing: DateComponents.self))
}
