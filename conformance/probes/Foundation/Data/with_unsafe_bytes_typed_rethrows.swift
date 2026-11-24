// SPDX-License-Identifier: Apache-2.0
// Boundary: an error thrown by the closure leaves through the deprecated withUnsafeBytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_typed_rethrows(_ r: Recorder) {
    struct Refused: Error {}
    let d = Data([1, 2])
    var caught = false
    do {
        let _: Int = try d.withUnsafeBytes { (_: UnsafePointer<UInt8>) in throw Refused() }
    } catch is Refused {
        caught = true
    } catch {}
    r.record("caught", caught)
}
