// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_byCaretPositions(_ r: Recorder) {
    let _: () -> NSString.EnumerationOptions = { NSString.EnumerationOptions.byCaretPositions }
    r.record("compiled", true)
}
