// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChangeKey.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChangeKey_init_rawValue(_ r: Recorder) {
    let f: (String) -> NSKeyValueChangeKey = { NSKeyValueChangeKey(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
