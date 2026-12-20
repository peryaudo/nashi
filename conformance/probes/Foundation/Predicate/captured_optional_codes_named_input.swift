// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct Country {
    let code: String
}

func probe_Foundation_Predicate_captured_optional_codes_named_input(_ r: Recorder) {
    let country = Country(code: "AB")
    let captures: [(String, [String]?)] = [
        ("nil", nil),
        ("empty", []),
        ("matching", ["CD", "AB"]),
        ("nonmatching", ["CD", "ab"])
    ]
    for (key, captured) in captures {
        let predicate = #Predicate<Country> { country in captured?.contains(country.code) == true }
        r.record(key, try? predicate.evaluate(country))
    }
}
