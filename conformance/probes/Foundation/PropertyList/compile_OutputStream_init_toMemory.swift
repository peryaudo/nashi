// SPDX-License-Identifier: Apache-2.0
// Compile probe of OutputStream.init(toMemory:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_OutputStream_init_toMemory(_ r: Recorder) {
    let f: () -> OutputStream = { OutputStream(toMemory: ()) }
    _ = f
    r.record("compiled", true)
}
