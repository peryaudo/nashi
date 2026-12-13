// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFileCoordinator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSFileCoordinator(_ r: Recorder) {
    let type: AnyObject.Type = NSFileCoordinator.self
    _ = type
    r.record("compiled", true)
}
