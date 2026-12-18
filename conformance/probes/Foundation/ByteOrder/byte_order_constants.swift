// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_byte_order_constants(_ r: Recorder) {
    r.record("unknown", NS_UnknownByteOrder)
    r.record("little", NS_LittleEndian)
    r.record("big", NS_BigEndian)
}
