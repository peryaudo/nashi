// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoderReadCorruptError, in another form than the public probe compile_NSCoderReadCorruptError.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoderReadCorruptError_other(_ r: Recorder) {
    let value = NSCoderReadCorruptError
    let typed: Int = value
    _ = typed
    r.record("compiled", true)
}
