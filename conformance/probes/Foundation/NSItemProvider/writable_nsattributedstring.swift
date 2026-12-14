// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_writable_nsattributedstring(_ r: Recorder) {
    let type: any NSItemProviderWriting.Type = NSAttributedString.self
    r.record("identifiers", type.writableTypeIdentifiersForItemProvider)
}
