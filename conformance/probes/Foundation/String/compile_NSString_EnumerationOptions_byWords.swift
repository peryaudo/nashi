// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_byWords(_ r: Recorder) {
    let _: () -> NSString.EnumerationOptions = { NSString.EnumerationOptions.byWords }
    r.record("compiled", true)
}
