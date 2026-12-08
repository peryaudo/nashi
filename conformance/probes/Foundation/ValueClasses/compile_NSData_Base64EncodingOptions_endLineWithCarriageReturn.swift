// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.Base64EncodingOptions.endLineWithCarriageReturn: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_Base64EncodingOptions_endLineWithCarriageReturn(_ r: Recorder) {
    let f: NSData.Base64EncodingOptions = .endLineWithCarriageReturn
    _ = f
    r.record("compiled", true)
}
