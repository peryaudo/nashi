// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_uti_conformance_direction(_ r: Recorder) {
    let cases = [
        ("png_to_image", "public.png", "public.image"),
        ("image_to_png", "public.image", "public.png"),
        ("png_to_item", "public.png", "public.item"),
        ("png_to_text", "public.png", "public.text"),
        ("png_to_image_uppercase", "public.png", "PUBLIC.IMAGE"),
        ("unknown_to_image", "org.example.nashi-unknown", "public.image"),
        ("unknown_to_self", "org.example.nashi-unknown", "org.example.nashi-unknown"),
    ]
    for (key, identifier, supertype) in cases {
        let predicate = NSPredicate(format: "%@ UTI-CONFORMS-TO %@", argumentArray: [identifier, supertype])
        r.record(key, predicate.evaluate(with: nil))
    }
}
