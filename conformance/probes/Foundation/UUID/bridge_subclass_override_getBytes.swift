// SPDX-License-Identifier: Apache-2.0
// An NSUUID subclass overriding getBytes(_:), converted to UUID.
import Foundation
import ProbeKit

private final class Sub: NSUUID {
    override func getBytes(_ uuid: UnsafeMutablePointer<UInt8>) {
        for i in 0..<16 { uuid[i] = UInt8(200 + i) }
    }
}

func probe_Foundation_UUID_bridge_subclass_override_getBytes(_ r: Recorder) {
    let s = Sub(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!
    r.record("bytes", withUnsafeBytes(of: (s as UUID).uuid) { $0.map { Int($0) } })
}
