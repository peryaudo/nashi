// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.allValues, in another form than the public probe compile_NSDictionary_allValues.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_allValues_other(_ r: Recorder) {
    let values: [Any] = NSDictionary().allValues
    _ = values
    r.record("compiled", true)
}
