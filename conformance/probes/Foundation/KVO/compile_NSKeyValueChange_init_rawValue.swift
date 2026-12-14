// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChange.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChange_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSKeyValueChange? = { NSKeyValueChange(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
