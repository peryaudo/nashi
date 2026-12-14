// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_item_conformance_image_types(_ r: Recorder) {
    for registered in ["public.gif", "public.tiff"] {
        let provider = NSItemProvider()
        provider.registerDataRepresentation(forTypeIdentifier: registered, visibility: .all) { done in
            done(Data([1]), nil)
            return nil
        }
        r.record(registered, provider.hasItemConformingToTypeIdentifier("public.image"))
    }
}
