// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_writer_visibility_string(_ r: Recorder) {
    let value: any NSItemProviderWriting = "value" as NSString
    let writerType = Swift.type(of: value)
    let identifier = "public.utf8-plain-text"
    r.record("class", writerType.itemProviderVisibilityForRepresentation?(withTypeIdentifier: identifier)?.rawValue)
    r.record("instance", value.itemProviderVisibilityForRepresentation?(withTypeIdentifier: identifier)?.rawValue)
}
