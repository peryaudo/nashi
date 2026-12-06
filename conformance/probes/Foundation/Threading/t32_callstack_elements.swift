// SPDX-License-Identifier: Apache-2.0
// T32: in the probe's body, every element of callStackSymbols is a non-empty string, and the
// count of each array read in two consecutive statements is the same.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t32_callstack_elements(_ r: Recorder) {
    let symbols = Thread.callStackSymbols
    r.record("all_symbols_non_empty", symbols.allSatisfy { !$0.isEmpty })
    let symbolsFirst = Thread.callStackSymbols.count
    let symbolsSecond = Thread.callStackSymbols.count
    r.record("symbols_count_stable", symbolsFirst == symbolsSecond)
    let addressesFirst = Thread.callStackReturnAddresses.count
    let addressesSecond = Thread.callStackReturnAddresses.count
    r.record("addresses_count_stable", addressesFirst == addressesSecond)
}
