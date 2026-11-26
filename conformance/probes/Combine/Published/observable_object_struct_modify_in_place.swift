// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: how often objectWillChange emits for a change of one member of a structure held by a published property.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_struct_modify_in_place(_ r: Recorder) {
    struct Point {
        var x: Int
        var y: Int
    }
    final class Model: ObservableObject {
        @Published var point: Point
        init(_ point: Point) {
            self.point = point
        }
    }
    let model = Model(Point(x: 1, y: 2))
    var seen: [String] = []
    let cancellable = model.objectWillChange.sink { [unowned model] _ in
        seen.append("will change, property \(model.point.x) \(model.point.y)")
    }
    model.point.x = 3
    model.point.y = 4
    r.record("seen", seen)
    withExtendedLifetime(cancellable) {}
}
