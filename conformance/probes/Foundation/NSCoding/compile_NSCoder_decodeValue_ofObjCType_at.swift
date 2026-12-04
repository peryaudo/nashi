// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeValue(ofObjCType:at:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeValue_ofObjCType_at(_ r: Recorder) {
    let f: (NSCoder) -> (UnsafePointer<CChar>, UnsafeMutableRawPointer) -> Void = NSCoder.decodeValue(ofObjCType:at:)
    _ = f
    r.record("compiled", true)
}
