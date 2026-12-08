// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.setSet(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_setSet(_ r: Recorder) {
    let f: (NSMutableSet, Set<AnyHashable>) -> Void = { $0.setSet($1) }
    _ = f
    r.record("compiled", true)
}
