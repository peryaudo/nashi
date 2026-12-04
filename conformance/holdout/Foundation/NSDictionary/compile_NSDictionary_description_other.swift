// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.description, in another form than the public probe compile_NSDictionary_description.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_description_other(_ r: Recorder) {
    let text: String = NSDictionary().description
    _ = text
    r.record("compiled", true)
}
