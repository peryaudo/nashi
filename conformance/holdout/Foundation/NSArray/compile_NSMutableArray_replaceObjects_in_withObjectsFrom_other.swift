// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.replaceObjects(in:withObjectsFrom:), in another form than the public probe compile_NSMutableArray_replaceObjects_in_withObjectsFrom.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_replaceObjects_in_withObjectsFrom_other(_ r: Recorder) {
    let f: (NSMutableArray) -> (NSRange, [Any]) -> Void = NSMutableArray.replaceObjects(in:withObjectsFrom:)
    _ = f
    r.record("compiled", true)
}
