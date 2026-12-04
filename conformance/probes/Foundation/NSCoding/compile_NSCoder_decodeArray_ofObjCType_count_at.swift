// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeArray(ofObjCType:count:at:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeArray_ofObjCType_count_at(_ r: Recorder) {
    let f: (NSCoder) -> (UnsafePointer<CChar>, Int, UnsafeMutableRawPointer) -> Void = NSCoder.decodeArray(ofObjCType:count:at:)
    _ = f
    r.record("compiled", true)
}
