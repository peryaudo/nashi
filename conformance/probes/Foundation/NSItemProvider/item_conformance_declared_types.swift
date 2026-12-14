// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_item_conformance_declared_types(_ r: Recorder) {
    let pairs = [
        ("public.html", "public.text"),
        ("public.rtf", "public.text"),
        ("public.url", "public.data")
    ]
    for (registered, requested) in pairs {
        let provider = NSItemProvider()
        provider.registerDataRepresentation(forTypeIdentifier: registered, visibility: .all) { done in
            done(Data([1]), nil)
            return nil
        }
        r.record(registered, provider.hasItemConformingToTypeIdentifier(requested))
    }
}
