// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_writer_visibility_web_url(_ r: Recorder) {
    let value: any NSItemProviderWriting = NSURL(string: "https://example.com/a")!
    let writerType = Swift.type(of: value)
    let identifier = "public.url"
    let classVisibility: NSItemProviderRepresentationVisibility? =
        writerType.itemProviderVisibilityForRepresentation?(withTypeIdentifier: identifier)
    let instanceVisibility: NSItemProviderRepresentationVisibility? =
        value.itemProviderVisibilityForRepresentation?(withTypeIdentifier: identifier)
    r.record("class", classVisibility?.rawValue)
    r.record("instance", instanceVisibility?.rawValue)
}
