// SPDX-License-Identifier: Apache-2.0
// Interaction: a copied iterator advances on its own.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_copy_independent(_ r: Recorder) {
    var a = Data([1, 2, 3]).makeIterator()
    _ = a.next()
    var b = a
    r.record("aNext", a.next())
    r.record("aNextAgain", a.next())
    r.record("bNext", b.next())
}
