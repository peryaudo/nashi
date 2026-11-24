// SPDX-License-Identifier: Apache-2.0
// An error thrown by the closure leaves through withUnsafeBytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_raw_rethrows(_ r: Recorder) {
    struct Refused: Error {}
    let d = Data([1])
    var caught = false
    do {
        try d.withUnsafeBytes { (_: UnsafeRawBufferPointer) in throw Refused() }
    } catch is Refused {
        caught = true
    } catch {}
    r.record("caught", caught)
}
