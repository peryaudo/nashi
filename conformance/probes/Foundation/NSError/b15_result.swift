// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b15_result_E: Error {
    case a, b
}

func probe_Foundation_NSError_b15_result(_ r: Recorder) {
    let v = PE_b15_result_E.b
    let result: Result<Int, any Error> = .failure(v)
    let direct = v as NSError
    if case .failure(let e) = result {
        let n = e as NSError
        r.record("same_domain", n.domain == direct.domain)
        r.record("same_code", n.code == direct.code)
    } else {
        r.record("not_failure", true)
    }
}
