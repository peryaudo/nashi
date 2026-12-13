// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVC_compile_NSKeyValueOperator_init_rawValue(_ r: Recorder) {
let f: (String) -> NSKeyValueOperator = { NSKeyValueOperator(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
