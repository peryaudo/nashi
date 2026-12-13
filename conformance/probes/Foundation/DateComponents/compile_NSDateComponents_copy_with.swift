// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_copy_with(_ r: Recorder) {
    let f: (NSDateComponents) -> (NSZone?) -> Any = NSDateComponents.copy(with:)
    _ = f
    r.record("compiled", true)
}
