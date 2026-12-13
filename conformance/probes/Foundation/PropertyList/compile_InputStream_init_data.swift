// SPDX-License-Identifier: Apache-2.0
// Compile probe of InputStream.init(data:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_InputStream_init_data(_ r: Recorder) {
    let f: (Data) -> InputStream = InputStream.init(data:)
    _ = f
    r.record("compiled", true)
}
