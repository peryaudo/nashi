// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_open_in_place_conformance_declared_types(_ r: Recorder) {
    let pairs = [
        ("public.html", "public.text"),
        ("public.rtf", "public.text"),
        ("public.url", "public.data")
    ]
    for (registered, requested) in pairs {
        let provider = NSItemProvider()
        provider.registerFileRepresentation(
            forTypeIdentifier: registered, fileOptions: .openInPlace, visibility: .all
        ) { _ in nil }
        r.record(registered, provider.hasRepresentationConforming(
            toTypeIdentifier: requested, fileOptions: .openInPlace
        ))
    }
}
