// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSharedObserversSnapshot: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueSharedObserversSnapshot(_ r: Recorder) {
    let type: AnyObject.Type = NSKeyValueSharedObserversSnapshot.self
    _ = type
    r.record("compiled", true)
}
