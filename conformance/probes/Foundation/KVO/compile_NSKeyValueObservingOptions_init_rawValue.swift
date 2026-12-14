// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservingOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSKeyValueObservingOptions = { NSKeyValueObservingOptions(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
