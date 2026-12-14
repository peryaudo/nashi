// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_open_in_place_conformance_image_types(_ r: Recorder) {
    for registered in ["public.gif", "public.tiff"] {
        let provider = NSItemProvider()
        provider.registerFileRepresentation(
            forTypeIdentifier: registered, fileOptions: .openInPlace, visibility: .all
        ) { _ in nil }
        r.record(registered, provider.hasRepresentationConforming(
            toTypeIdentifier: "public.image", fileOptions: .openInPlace
        ))
    }
}
