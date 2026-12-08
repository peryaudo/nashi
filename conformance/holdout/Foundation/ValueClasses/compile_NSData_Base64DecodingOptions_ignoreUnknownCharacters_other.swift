// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.Base64DecodingOptions.ignoreUnknownCharacters in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_Base64DecodingOptions_ignoreUnknownCharacters_other(_ r: Recorder) {
    let f: UInt = NSData.Base64DecodingOptions.ignoreUnknownCharacters.rawValue
    _ = f
    r.record("compiled", true)
}
