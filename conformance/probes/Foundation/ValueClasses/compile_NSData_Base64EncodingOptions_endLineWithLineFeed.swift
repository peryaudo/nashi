// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.Base64EncodingOptions.endLineWithLineFeed: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_Base64EncodingOptions_endLineWithLineFeed(_ r: Recorder) {
    let f: NSData.Base64EncodingOptions = .endLineWithLineFeed
    _ = f
    r.record("compiled", true)
}
