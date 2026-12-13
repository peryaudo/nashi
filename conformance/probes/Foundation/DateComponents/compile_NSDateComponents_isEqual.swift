// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_isEqual(_ r: Recorder) {
    let f: (NSDateComponents) -> (Any?) -> Bool = NSDateComponents.isEqual(_:)
    _ = f
    r.record("compiled", true)
}
