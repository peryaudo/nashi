// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSGetSizeAndAlignment(_:_:_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_func_NSGetSizeAndAlignment(_ r: Recorder) {
    let f: (UnsafePointer<CChar>, UnsafeMutablePointer<Int>?, UnsafeMutablePointer<Int>?) -> UnsafePointer<CChar> = NSGetSizeAndAlignment
    _ = f
    r.record("compiled", true)
}
