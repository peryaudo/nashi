// SPDX-License-Identifier: Apache-2.0
// Compile probe of IndexPath through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_IndexPath_name(_ r: Recorder) {
    r.record("name", String(describing: IndexPath.self))
}
