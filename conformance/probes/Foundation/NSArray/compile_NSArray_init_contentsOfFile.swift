// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(contentsOfFile:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_contentsOfFile(_ r: Recorder) {
    let f: (String) -> NSArray? = NSArray.init(contentsOfFile:)
    _ = f
    r.record("compiled", true)
}
