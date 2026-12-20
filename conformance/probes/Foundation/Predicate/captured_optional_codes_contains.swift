// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct CapturedCodesInput {
    let name: String
    let code: String
    let codes: [String]?
}

func probe_Foundation_Predicate_captured_optional_codes_contains(_ r: Recorder) {
    let inputs = [
        CapturedCodesInput(name: "First", code: "AB", codes: nil),
        CapturedCodesInput(name: "Second", code: "AB", codes: []),
        CapturedCodesInput(name: "Third", code: "AB", codes: ["CD", "AB"]),
        CapturedCodesInput(name: "Fourth", code: "AB", codes: ["CD", "ab"])
    ]
    for (key, input) in zip(["nil", "empty", "matching", "nonmatching"], inputs) {
        let captured = input.codes
        let predicate = #Predicate<CapturedCodesInput> { input in
            captured.flatMap { codes in codes.contains(input.code) } == true
        }
        r.record(key, try? predicate.evaluate(input))
    }
}
