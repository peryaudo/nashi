// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.Base64EncodingOptions.lineLength64Characters in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_Base64EncodingOptions_lineLength64Characters_other(_ r: Recorder) {
    let f: NSData.Base64EncodingOptions = [.lineLength64Characters, .endLineWithLineFeed]
    _ = f
    r.record("compiled", true)
}
