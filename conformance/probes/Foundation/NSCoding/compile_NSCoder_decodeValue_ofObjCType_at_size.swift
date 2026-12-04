// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeValue(ofObjCType:at:size:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeValue_ofObjCType_at_size(_ r: Recorder) {
    let f: (NSCoder) -> (UnsafePointer<CChar>, UnsafeMutableRawPointer, Int) -> Void = NSCoder.decodeValue(ofObjCType:at:size:)
    _ = f
    r.record("compiled", true)
}
