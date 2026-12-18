// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_host_order_membership(_ r: Recorder) {
    let order = NSHostByteOrder()
    r.record("big", order == NS_BigEndian)
    r.record("unknown", order == NS_UnknownByteOrder)
    r.record("known", [NS_LittleEndian, NS_BigEndian].contains(order))
}
