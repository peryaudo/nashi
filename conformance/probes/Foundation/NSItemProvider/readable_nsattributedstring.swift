// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_readable_nsattributedstring(_ r: Recorder) {
    let type: any NSItemProviderReading.Type = NSAttributedString.self
    r.record("identifiers", type.readableTypeIdentifiersForItemProvider)
}
