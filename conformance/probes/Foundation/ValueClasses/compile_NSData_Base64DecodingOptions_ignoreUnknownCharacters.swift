// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.Base64DecodingOptions.ignoreUnknownCharacters: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_Base64DecodingOptions_ignoreUnknownCharacters(_ r: Recorder) {
    let f: NSData.Base64DecodingOptions = .ignoreUnknownCharacters
    _ = f
    r.record("compiled", true)
}
