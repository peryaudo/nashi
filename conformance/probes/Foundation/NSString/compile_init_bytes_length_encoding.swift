// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_init_bytes_length_encoding(_ r: Recorder) {
    let f: (UnsafeRawPointer, Int, UInt) -> NSString? = NSString.init(bytes:length:encoding:)
    _ = f
    r.record("compiled", true)
}
