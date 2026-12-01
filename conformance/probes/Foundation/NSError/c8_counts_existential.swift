// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_c8_counts_existential_Counts: @unchecked Sendable {
    var domain = 0
    var code = 0
    var userInfo = 0
    var all: [Int] { [domain, code, userInfo] }
}

enum PE_c8_counts_existential_Shared {
    static let counts = PE_c8_counts_existential_Counts()
}

struct PE_c8_counts_existential_E: CustomNSError {
    static var errorDomain: String {
        PE_c8_counts_existential_Shared.counts.domain += 1
        return "probe.NSError.c8_counts_existential"
    }
    var errorCode: Int {
        PE_c8_counts_existential_Shared.counts.code += 1
        return 8
    }
    var errorUserInfo: [String: Any] {
        PE_c8_counts_existential_Shared.counts.userInfo += 1
        return ["k": "v"]
    }
}

func probe_Foundation_NSError_c8_counts_existential(_ r: Recorder) {
    let counts = PE_c8_counts_existential_Shared.counts
    let start = counts.all
    func since() -> [Int] { zip(counts.all, start).map { $0 - $1 } }
    let value = PE_c8_counts_existential_E()
    let held: any Error = value
    let first = held as NSError
    r.record("after_first_cast", since())
    _ = first.code
    _ = first.code
    _ = first.userInfo
    _ = first.userInfo
    r.record("after_first_reads", since())
    let second = held as NSError
    r.record("after_second_cast", since())
    _ = second.code
    _ = second.code
    _ = second.userInfo
    _ = second.userInfo
    r.record("after_second_reads", since())
    r.record("same_object", first === second)
}
