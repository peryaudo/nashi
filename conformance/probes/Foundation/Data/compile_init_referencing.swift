// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(referencing:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_referencing(_ r: Recorder) {
    let f: (NSData) -> Data = Data.init(referencing:)
    _ = f
    r.record("compiles", true)
}
