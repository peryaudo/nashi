// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_host_order_native_bytes(_ r: Recorder) {
    let bytes = withUnsafeBytes(of: UInt16(1)) { Array($0) }
    let expected = bytes.first == 1 ? NS_LittleEndian : NS_BigEndian
    r.record("matches_native_bytes", NSHostByteOrder() == expected)
}
