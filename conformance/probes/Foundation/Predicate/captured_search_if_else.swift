// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct CapturedSearchInput {
    let name: String
    let code: String
    let codes: [String]? = nil
}

func probe_Foundation_Predicate_captured_search_if_else(_ r: Recorder) {
    let inputs = [
        CapturedSearchInput(name: "Café", code: "A"),
        CapturedSearchInput(name: "CAFETERIA", code: "B"),
        CapturedSearchInput(name: "Tea", code: "C"),
        CapturedSearchInput(name: "", code: "D")
    ]
    for (key, captured) in [("empty", ""), ("nonempty", "cafe")] {
        let predicate = #Predicate<CapturedSearchInput> {
            if captured.isEmpty {
                return true
            } else {
                return $0.name.localizedStandardContains(captured)
            }
        }
        r.record(key, inputs.map { try? predicate.evaluate($0) })
    }
}
