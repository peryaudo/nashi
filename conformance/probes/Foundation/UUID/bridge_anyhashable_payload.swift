// SPDX-License-Identifier: Apache-2.0
// The dynamic type inside AnyHashable(NSUUID), with the documentation's example.
import Foundation
import ProbeKit

private let example = UUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!

func probe_Foundation_UUID_bridge_anyhashable_payload(_ r: Recorder) {
    let base = AnyHashable(example as NSUUID).base
    r.record("isUUID", base is UUID)
    r.record("isNSUUID", base is NSUUID)
}
