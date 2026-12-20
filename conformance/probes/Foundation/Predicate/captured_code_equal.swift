// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct CapturedCodeInput {
    let name: String
    let code: String
    let codes: [String]? = nil
}

func probe_Foundation_Predicate_captured_code_equal(_ r: Recorder) {
    let captured = "AB"
    let predicate = #Predicate<CapturedCodeInput> { $0.code == captured }
    let inputs = [
        CapturedCodeInput(name: "First", code: "AB"),
        CapturedCodeInput(name: "Second", code: "ab"),
        CapturedCodeInput(name: "Third", code: "ABC"),
        CapturedCodeInput(name: "Fourth", code: "")
    ]
    r.record("results", inputs.map { try? predicate.evaluate($0) })
}
