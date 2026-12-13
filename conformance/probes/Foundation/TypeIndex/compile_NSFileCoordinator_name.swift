// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFileCoordinator through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSFileCoordinator_name(_ r: Recorder) {
    r.record("name", String(describing: NSFileCoordinator.self))
}
