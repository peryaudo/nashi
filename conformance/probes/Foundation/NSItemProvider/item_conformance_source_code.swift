// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_item_conformance_source_code(_ r: Recorder) {
    let provider = NSItemProvider(item: Data([1]) as NSData, typeIdentifier: "public.c-source")
    for query in ["public.source-code", "public.plain-text", "public.text", "public.image"] {
        r.record(query, provider.hasItemConformingToTypeIdentifier(query))
    }
}
