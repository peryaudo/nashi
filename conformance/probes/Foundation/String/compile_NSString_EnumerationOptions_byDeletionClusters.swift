// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_byDeletionClusters(_ r: Recorder) {
    let _: () -> NSString.EnumerationOptions = { NSString.EnumerationOptions.byDeletionClusters }
    r.record("compiled", true)
}
