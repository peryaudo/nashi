// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortOptions:OptionSet, in another form than the public probe compile_NSSortOptions_conforms_optionset.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSSortOptions_conforms_optionset_other(_ r: Recorder) {
    func union<T: OptionSet>(_ a: T, _ b: T) -> T { a.union(b) }
    let value: NSSortOptions = union(NSSortOptions.stable, NSSortOptions.concurrent)
    _ = value
    r.record("conforms", true)
}
