// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_init_unlabeled(_ r: Recorder) {
    let _: ([NSString.EnumerationOptions]) -> NSString.EnumerationOptions = { NSString.EnumerationOptions($0) }
    r.record("compiled", true)
}
