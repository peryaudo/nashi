// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.setSet(_:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_setSet_other(_ r: Recorder) {
    let m = NSMutableSet()
    m.setSet([AnyHashable(4)])
    r.record("compiled", true)
}
