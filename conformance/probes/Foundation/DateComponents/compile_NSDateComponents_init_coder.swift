// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSDateComponents? = NSDateComponents.init(coder:)
    _ = f
    r.record("compiled", true)
}
