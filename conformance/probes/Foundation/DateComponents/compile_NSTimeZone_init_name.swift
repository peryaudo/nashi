// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSTimeZone_init_name(_ r: Recorder) {
    let f: (String) -> NSTimeZone? = { NSTimeZone(name: $0) }; _ = f
    r.record("compiled", true)
}
