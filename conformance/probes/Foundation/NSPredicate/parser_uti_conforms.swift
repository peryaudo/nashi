// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_uti_conforms(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "'public.png' UTI-CONFORMS-TO 'public.image'")
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: ["name": "leaf"]))
}
