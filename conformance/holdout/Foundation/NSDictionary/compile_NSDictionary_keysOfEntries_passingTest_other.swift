// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.keysOfEntries(passingTest:), in another form than the public probe compile_NSDictionary_keysOfEntries_passingTest.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_keysOfEntries_passingTest_other(_ r: Recorder) {
    let f: (NSDictionary) -> Set<AnyHashable> = { $0.keysOfEntries(passingTest: { _, _, _ in true }) }
    _ = f
    r.record("compiled", true)
}
