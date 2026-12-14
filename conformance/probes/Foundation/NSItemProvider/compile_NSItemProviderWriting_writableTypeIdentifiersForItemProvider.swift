// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderWriting_writableTypeIdentifiersForItemProvider(_ r: Recorder) {
    let _: [String] = NSString.writableTypeIdentifiersForItemProvider
    r.record("compiled", true)
}
