// SPDX-License-Identifier: Apache-2.0
// T23: callStackSymbols and callStackReturnAddresses read in the probe's body are not empty and
// have one count; inside a function the body calls, callStackSymbols has more elements.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t23_callstack(_ r: Recorder) {
    let symbols = Thread.callStackSymbols
    let addresses = Thread.callStackReturnAddresses
    @inline(never) func deeper() -> Int { Thread.callStackSymbols.count }
    let inner = deeper()
    r.record("non_empty", [!symbols.isEmpty, !addresses.isEmpty])
    r.record("counts_equal", symbols.count == addresses.count)
    r.record("deeper_has_more", inner > symbols.count)
}
