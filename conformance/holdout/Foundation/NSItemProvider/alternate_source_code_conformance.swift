// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_source_code_conformance(_ r: Recorder) {
    let provider = NSItemProvider(
        item: Data([2, 3]) as NSData, typeIdentifier: "public.objective-c-plus-plus-source"
    )
    for query in ["public.source-code", "public.plain-text", "public.text", "public.audio"] {
        r.record(query, provider.hasItemConformingToTypeIdentifier(query))
    }
}
