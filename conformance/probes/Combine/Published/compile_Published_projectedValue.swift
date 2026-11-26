// SPDX-License-Identifier: Apache-2.0
// Compile probe: projectedValue of Published is a Published.Publisher with a mutating getter and a setter, and is what the $ prefix gives.
import Combine
import ProbeKit

func probe_Combine_Published_compile_Published_projectedValue(_ r: Recorder) {
    final class Model {
        @Published var number = 0
    }
    let get: (inout Published<Int>) -> Published<Int>.Publisher = { $0.projectedValue }
    let set: (inout Published<Int>, Published<Int>.Publisher) -> Void = { $0.projectedValue = $1 }
    let projected: (Model) -> Published<Int>.Publisher = { $0.$number }
    let assign: (Model, Published<Int>.Publisher) -> Void = { $0.$number = $1 }
    _ = (get, set, projected, assign)

    r.record("compiles", true)
}
