// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_writable_nsurl(_ r: Recorder) {
    let type: any NSItemProviderWriting.Type = NSURL.self
    r.record("identifiers", type.writableTypeIdentifiersForItemProvider)
}
