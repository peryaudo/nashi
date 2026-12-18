// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_host_order(_ r: Recorder) {
    r.record("host", NSHostByteOrder())
    r.record("little", NSHostByteOrder() == NS_LittleEndian)
}
