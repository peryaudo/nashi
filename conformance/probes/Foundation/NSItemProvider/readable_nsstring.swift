// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_readable_nsstring(_ r: Recorder) {
    let type: any NSItemProviderReading.Type = NSString.self
    r.record("identifiers", type.readableTypeIdentifiersForItemProvider)
}
