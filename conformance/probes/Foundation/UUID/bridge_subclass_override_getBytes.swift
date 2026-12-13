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
    let s = Sub()
    r.record("bytes", withUnsafeBytes(of: (s as UUID).uuid) { $0.map { Int($0) } })
}
