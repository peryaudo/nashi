// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_byte_order_distinct(_ r: Recorder) {
    r.record("distinct", Set([NS_UnknownByteOrder, NS_LittleEndian, NS_BigEndian]).count)
}
