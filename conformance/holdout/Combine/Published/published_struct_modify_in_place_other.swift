// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a change of one member of a structure held by the property publishes, how often, and what the property reads meanwhile.
// The public set observes the same behavior with other inputs in published_struct_modify_in_place.
import Combine
import ProbeKit

func probe_Combine_Published_published_struct_modify_in_place_other(_ r: Recorder) {
    struct Point {
        var x: String
        var y: String
    }
    final class Model {
        @Published var point: Point
        init(_ point: Point) {
            self.point = point
        }
    }
    let model = Model(Point(x: "x", y: "y"))
    var seen: [String] = []
    let cancellable = model.$point.sink { [unowned model] in
        seen.append("received \($0.x) \($0.y), property \(model.point.x) \(model.point.y)")
    }
    model.point.x = "z"
    r.record("seen", seen)
    r.record("property", "\(model.point.x) \(model.point.y)")
    withExtendedLifetime(cancellable) {}
}
