// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_readable_nsuseractivity(_ r: Recorder) {
    let type: any NSItemProviderReading.Type = NSUserActivity.self
    r.record("identifiers", type.readableTypeIdentifiersForItemProvider)
}
