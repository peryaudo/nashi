// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderReading_readableTypeIdentifiersForItemProvider(_ r: Recorder) {
    let _: [String] = NSString.readableTypeIdentifiersForItemProvider
    r.record("compiled", true)
}
