// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.indexesOfObjects(passingTest:), in another form than the public probe compile_NSArray_indexesOfObjects_passingTest.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_indexesOfObjects_passingTest_other(_ r: Recorder) {
    let f: (NSArray) -> IndexSet = { $0.indexesOfObjects(passingTest: { _, _, _ in false }) }
    _ = f
    r.record("compiled", true)
}
