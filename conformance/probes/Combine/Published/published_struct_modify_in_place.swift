// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a change of one member of a structure held by the property publishes, how often, and what the property reads meanwhile.
import Combine
import ProbeKit

func probe_Combine_Published_published_struct_modify_in_place(_ r: Recorder) {
    struct Point {
        var x: Int
        var y: Int
    }
    final class Model {
        @Published var point: Point
        init(_ point: Point) {
            self.point = point
        }
    }
    let model = Model(Point(x: 1, y: 2))
    var seen: [String] = []
    let cancellable = model.$point.sink { [unowned model] in
        seen.append("received \($0.x) \($0.y), property \(model.point.x) \(model.point.y)")
    }
    model.point.x = 3
    r.record("seen", seen)
    r.record("property", "\(model.point.x) \(model.point.y)")
    withExtendedLifetime(cancellable) {}
}
