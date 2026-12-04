// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder, in another form than the public probe compile_class_NSCoder.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_class_NSCoder_other(_ r: Recorder) {
    let type: AnyClass = NSCoder.self
    _ = type
    r.record("compiled", true)
}
