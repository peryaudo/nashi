// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_bySentences(_ r: Recorder) {
    let _: () -> NSString.EnumerationOptions = { NSString.EnumerationOptions.bySentences }
    r.record("compiled", true)
}
