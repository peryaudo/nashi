// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p5_default_description_facts_other(_ r: Recorder) {
    let codes: [Int] = [1, -1, 1_000_000, Int.min]
    let texts = codes.map { NSError(domain: "probe.NSError.p5_default_description_facts_other", code: $0).localizedDescription }
    r.record("contains_domain", texts.map { $0.contains("probe.NSError.p5_default_description_facts_other") })
    r.record("contains_code", zip(codes, texts).map { $1.contains(String($0)) })
    r.record("first_two_differ", texts[0] != texts[1])
    r.record("same_inputs_same_text", NSError(domain: "probe.NSError.p5_default_description_facts_other", code: codes[0]).localizedDescription == texts[0])
}
