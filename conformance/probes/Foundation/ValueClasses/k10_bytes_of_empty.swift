// SPDX-License-Identifier: Apache-2.0
// K10: bytes of an empty object assigns to a non-optional UnsafeRawPointer.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k10_bytes_of_empty(_ r: Recorder) {
    let f: () -> UnsafeRawPointer = {
        let p: UnsafeRawPointer = NSData().bytes
        return p
    }
    _ = f
    r.record("compiled", true)
}
