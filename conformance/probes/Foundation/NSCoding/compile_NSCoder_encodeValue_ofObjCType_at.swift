// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeValue(ofObjCType:at:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeValue_ofObjCType_at(_ r: Recorder) {
    let f: (NSCoder) -> (UnsafePointer<CChar>, UnsafeRawPointer) -> Void = NSCoder.encodeValue(ofObjCType:at:)
    _ = f
    r.record("compiled", true)
}
