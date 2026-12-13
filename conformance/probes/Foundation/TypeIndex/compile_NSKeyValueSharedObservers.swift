// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSharedObservers: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueSharedObservers(_ r: Recorder) {
    let type: AnyObject.Type = NSKeyValueSharedObservers.self
    _ = type
    r.record("compiled", true)
}
