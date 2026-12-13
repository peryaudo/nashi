// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSharedObservers as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueSharedObservers_other(_ r: Recorder) {
    let type: Any.Type = NSKeyValueSharedObservers.self
    r.record("isType", type == type)
}
