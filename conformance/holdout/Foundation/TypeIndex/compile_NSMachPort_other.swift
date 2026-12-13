// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMachPort as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMachPort_other(_ r: Recorder) {
    let type: Any.Type = NSMachPort.self
    r.record("isType", type == type)
}
