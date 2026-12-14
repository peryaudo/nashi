// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_uti_equality_identifiers(_ r: Recorder) {
    let cases = [
        ("same", "public.png"),
        ("case_variant", "PUBLIC.PNG"),
        ("different", "public.image"),
        ("unknown", "org.example.nashi-unknown"),
    ]
    for (key, identifier) in cases {
        let predicate = NSPredicate(format: "%@ UTI-EQUALS %@", argumentArray: ["public.png", identifier])
        r.record(key, predicate.evaluate(with: nil))
    }
}
