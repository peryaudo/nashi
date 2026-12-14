// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_writable_nsuseractivity(_ r: Recorder) {
    let type: any NSItemProviderWriting.Type = NSUserActivity.self
    r.record("identifiers", type.writableTypeIdentifiersForItemProvider)
}
