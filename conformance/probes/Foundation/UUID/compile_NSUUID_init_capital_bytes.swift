// SPDX-License-Identifier: Apache-2.0
// Compile probe of the capitalised label of NSUUID.init(UUIDBytes:): may Swift code call it?
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_capital_bytes(_ r: Recorder) {
    let o: NSUUID = NSUUID(UUIDBytes: nil)
    _ = o
    r.record("compiles", true)
}
