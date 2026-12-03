// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_BlockOperation_conforms_nsobjectprotocol_other(_ r: Recorder) {
    let object: any NSObjectProtocol = BlockOperation()
    _ = object
    r.record("compiled", true)
}
